#include "speech_recognition_channel.h"

#include <flutter/standard_method_codec.h>
#include <sapi.h>
#include <wrl/client.h>

#include <algorithm>
#include <string>
#include <vector>

using Microsoft::WRL::ComPtr;

namespace {

// Mensagem com o resultado da escuta, postada da thread de escuta para a
// janela de mensagens, que responde ao Dart na thread da UI.
constexpr UINT kOutcomeMessage = WM_APP + 0x51;
constexpr wchar_t kWindowClass[] = L"DivingDownSpeechRecognition";

// Sem começar a falar em 10 s, a escuta acaba sem fala; depois do início de
// uma frase há mais 15 s para ela terminar.
constexpr DWORD kSilenceMs = 10000;
constexpr DWORD kPhraseMs = 15000;
constexpr ULONG kMaxAlternates = 5;
// A frase inteira (`SP_GETWHOLEPHRASE` é um enum com sinal).
constexpr ULONG kWholePhrase = static_cast<ULONG>(SPPR_ALL_ELEMENTS);

struct Outcome {
  std::string code;  // vazio quando ouviu
  std::vector<std::string> alternatives;
};

std::string Utf8(const wchar_t* text) {
  if (text == nullptr || *text == L'\0') return {};
  int size = WideCharToMultiByte(CP_UTF8, 0, text, -1, nullptr, 0, nullptr, nullptr);
  if (size <= 1) return {};
  std::string out(size - 1, '\0');
  WideCharToMultiByte(CP_UTF8, 0, text, -1, out.data(), size, nullptr, nullptr);
  return out;
}

// Libera o que o SAPI pôs no evento (o que o `SpClearEvent` do sphelper.h
// faria, sem depender do ATL).
void ClearEvent(SPEVENT& event) {
  if (event.lParam == 0) return;
  if (event.elParamType == SPET_LPARAM_IS_OBJECT) {
    reinterpret_cast<IUnknown*>(event.lParam)->Release();
  } else if (event.elParamType == SPET_LPARAM_IS_POINTER ||
             event.elParamType == SPET_LPARAM_IS_STRING) {
    CoTaskMemFree(reinterpret_cast<void*>(event.lParam));
  }
  event.lParam = 0;
}

ComPtr<ISpObjectTokenCategory> Category(const wchar_t* id) {
  ComPtr<ISpObjectTokenCategory> category;
  if (FAILED(CoCreateInstance(CLSID_SpObjectTokenCategory, nullptr, CLSCTX_ALL,
                              IID_PPV_ARGS(&category))) ||
      FAILED(category->SetId(id, FALSE))) {
    return nullptr;
  }
  return category;
}

// O reconhecedor instalado do idioma 411 (japonês), ex.: MS-1041-80-DESK.
ComPtr<ISpObjectToken> JapaneseRecognizer() {
  ComPtr<ISpObjectTokenCategory> category = Category(SPCAT_RECOGNIZERS);
  ComPtr<IEnumSpObjectTokens> tokens;
  if (!category ||
      FAILED(category->EnumTokens(L"Language=411", nullptr, &tokens))) {
    return nullptr;
  }
  ComPtr<ISpObjectToken> token;
  ULONG fetched = 0;
  if (tokens->Next(1, &token, &fetched) != S_OK || fetched != 1) return nullptr;
  return token;
}

// A entrada de áudio padrão do sistema (o microfone).
ComPtr<ISpObjectToken> DefaultAudioIn() {
  ComPtr<ISpObjectTokenCategory> category = Category(SPCAT_AUDIOIN);
  LPWSTR id = nullptr;
  if (!category || FAILED(category->GetDefaultTokenId(&id))) return nullptr;
  ComPtr<ISpObjectToken> token;
  HRESULT hr = CoCreateInstance(CLSID_SpObjectToken, nullptr, CLSCTX_ALL,
                                IID_PPV_ARGS(&token));
  if (SUCCEEDED(hr)) hr = token->SetId(nullptr, id, FALSE);
  CoTaskMemFree(id);
  return SUCCEEDED(hr) ? token : nullptr;
}

// A frase reconhecida e as alternativas, sem repetir, a principal primeiro.
Outcome FromResult(ISpRecoResult* result) {
  Outcome out;
  auto add = [&out](LPWSTR text) {
    std::string s = Utf8(text);
    CoTaskMemFree(text);
    if (!s.empty() && std::find(out.alternatives.begin(), out.alternatives.end(), s) ==
                          out.alternatives.end()) {
      out.alternatives.push_back(s);
    }
  };
  LPWSTR text = nullptr;
  if (SUCCEEDED(result->GetText(0, kWholePhrase, TRUE, &text,
                                nullptr))) {
    add(text);
  }
  ISpPhraseAlt* alternates[kMaxAlternates] = {};
  ULONG count = 0;
  if (SUCCEEDED(result->GetAlternates(0, kWholePhrase, kMaxAlternates,
                                      alternates, &count))) {
    for (ULONG i = 0; i < count; i++) {
      LPWSTR alt = nullptr;
      if (SUCCEEDED(alternates[i]->GetText(0, kWholePhrase,
                                            TRUE, &alt, nullptr))) {
        add(alt);
      }
      alternates[i]->Release();
    }
  }
  if (out.alternatives.empty()) out.code = "no_speech";
  return out;
}

// Ouve uma frase em japonês; roda fora da thread da UI. [cancel] sinalizado
// (pelo `stop`) encerra a escuta sem fala.
Outcome RecognizeOnce(HANDLE cancel) {
  ComPtr<ISpObjectToken> engine = JapaneseRecognizer();
  if (!engine) return {"unavailable"};
  ComPtr<ISpRecognizer> recognizer;
  if (FAILED(CoCreateInstance(CLSID_SpInprocRecognizer, nullptr, CLSCTX_ALL,
                              IID_PPV_ARGS(&recognizer))) ||
      FAILED(recognizer->SetRecognizer(engine.Get()))) {
    return {"unavailable"};
  }
  ComPtr<ISpObjectToken> audio = DefaultAudioIn();
  if (!audio || FAILED(recognizer->SetInput(audio.Get(), TRUE))) {
    return {"permission"};
  }

  ComPtr<ISpRecoContext> context;
  ComPtr<ISpRecoGrammar> grammar;
  const ULONGLONG interest = SPFEI(SPEI_RECOGNITION) | SPFEI(SPEI_FALSE_RECOGNITION) |
                             SPFEI(SPEI_PHRASE_START) | SPFEI(SPEI_END_SR_STREAM);
  if (FAILED(recognizer->CreateRecoContext(&context)) ||
      FAILED(context->SetMaxAlternates(kMaxAlternates)) ||
      FAILED(context->SetInterest(interest, interest)) ||
      FAILED(context->SetNotifyWin32Event()) ||
      FAILED(context->CreateGrammar(0, &grammar)) ||
      FAILED(grammar->LoadDictation(nullptr, SPLO_STATIC))) {
    return {"failed"};
  }
  HRESULT hr = grammar->SetDictationState(SPRS_ACTIVE);
  if (SUCCEEDED(hr)) hr = recognizer->SetRecoState(SPRST_ACTIVE);
  if (FAILED(hr)) return {hr == E_ACCESSDENIED ? "permission" : "failed"};

  HANDLE handles[2] = {context->GetNotifyEventHandle(), cancel};
  ULONGLONG deadline = GetTickCount64() + kSilenceMs;
  Outcome out{"no_speech"};
  bool done = false;
  while (!done) {
    ULONGLONG now = GetTickCount64();
    if (now >= deadline) break;
    DWORD wait = WaitForMultipleObjects(2, handles, FALSE,
                                        static_cast<DWORD>(deadline - now));
    if (wait != WAIT_OBJECT_0) {
      if (wait != WAIT_OBJECT_0 + 1 && wait != WAIT_TIMEOUT) out = {"failed"};
      break;
    }
    SPEVENT event = {};
    ULONG fetched = 0;
    while (!done && context->GetEvents(1, &event, &fetched) == S_OK && fetched == 1) {
      switch (event.eEventId) {
        case SPEI_PHRASE_START:
          deadline = GetTickCount64() + kPhraseMs;
          break;
        case SPEI_FALSE_RECOGNITION:
          done = true;
          break;
        case SPEI_RECOGNITION:
          out = FromResult(reinterpret_cast<ISpRecoResult*>(event.lParam));
          done = true;
          break;
        case SPEI_END_SR_STREAM:
          // O áudio acabou: sem microfone liberado, o stream falha.
          if (FAILED(static_cast<HRESULT>(event.lParam))) out = {"permission"};
          done = true;
          break;
        default:
          break;
      }
      ClearEvent(event);
    }
  }
  grammar->SetDictationState(SPRS_INACTIVE);
  recognizer->SetRecoState(SPRST_INACTIVE);
  return out;
}

}  // namespace

SpeechRecognitionChannel::SpeechRecognitionChannel(
    flutter::BinaryMessenger* messenger) {
  WNDCLASS window_class = {};
  window_class.lpfnWndProc = WindowProc;
  window_class.hInstance = GetModuleHandle(nullptr);
  window_class.lpszClassName = kWindowClass;
  RegisterClass(&window_class);
  message_window_ = CreateWindowEx(0, kWindowClass, L"", 0, 0, 0, 0, 0,
                                   HWND_MESSAGE, nullptr,
                                   GetModuleHandle(nullptr), nullptr);
  SetWindowLongPtr(message_window_, GWLP_USERDATA,
                   reinterpret_cast<LONG_PTR>(this));
  cancel_event_ = CreateEvent(nullptr, TRUE, FALSE, nullptr);

  channel_ = std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
      messenger, "diving_down/speech_recognition",
      &flutter::StandardMethodCodec::GetInstance());
  channel_->SetMethodCallHandler([this](const auto& call, auto result) {
    HandleMethodCall(call, std::move(result));
  });
}

SpeechRecognitionChannel::~SpeechRecognitionChannel() {
  channel_->SetMethodCallHandler(nullptr);
  SetEvent(cancel_event_);
  if (worker_.joinable()) worker_.join();
  DestroyWindow(message_window_);
  CloseHandle(cancel_event_);
}

void SpeechRecognitionChannel::HandleMethodCall(
    const flutter::MethodCall<flutter::EncodableValue>& call,
    std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
  if (call.method_name() == "stop") {
    SetEvent(cancel_event_);
    result->Success();
    return;
  }
  if (call.method_name() != "hear") {
    result->NotImplemented();
    return;
  }
  if (pending_) {
    result->Error("failed", "Já está ouvindo.");
    return;
  }
  // A escuta anterior já respondeu; a thread dela só falta terminar.
  if (worker_.joinable()) worker_.join();
  ResetEvent(cancel_event_);
  pending_ = std::move(result);
  worker_ = std::thread([window = message_window_, cancel = cancel_event_]() {
    CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);
    auto* outcome = new Outcome(RecognizeOnce(cancel));
    CoUninitialize();
    if (!PostMessage(window, kOutcomeMessage, 0,
                     reinterpret_cast<LPARAM>(outcome))) {
      delete outcome;
    }
  });
}

LRESULT CALLBACK SpeechRecognitionChannel::WindowProc(HWND hwnd, UINT message,
                                                      WPARAM wparam,
                                                      LPARAM lparam) {
  if (message != kOutcomeMessage) {
    return DefWindowProc(hwnd, message, wparam, lparam);
  }
  std::unique_ptr<Outcome> outcome(reinterpret_cast<Outcome*>(lparam));
  auto* self = reinterpret_cast<SpeechRecognitionChannel*>(
      GetWindowLongPtr(hwnd, GWLP_USERDATA));
  if (self == nullptr || !self->pending_) return 0;
  auto result = std::move(self->pending_);
  if (!outcome->code.empty()) {
    result->Error(outcome->code);
    return 0;
  }
  flutter::EncodableList alternatives;
  for (const auto& text : outcome->alternatives) {
    alternatives.emplace_back(text);
  }
  result->Success(flutter::EncodableValue(flutter::EncodableMap{
      {flutter::EncodableValue("alternatives"),
       flutter::EncodableValue(std::move(alternatives))},
  }));
  return 0;
}
