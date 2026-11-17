#ifndef RUNNER_SPEECH_RECOGNITION_CHANNEL_H_
#define RUNNER_SPEECH_RECOGNITION_CHANNEL_H_

#include <flutter/binary_messenger.h>
#include <flutter/encodable_value.h>
#include <flutter/method_channel.h>
#include <windows.h>

#include <memory>
#include <thread>

// Canal `diving_down/speech_recognition` (design.md, "WinHearer + canal
// nativo"): `hear` ouve uma frase com o reconhecedor SAPI japonês (idioma 411)
// e devolve `{alternatives: [...]}` ou um erro `no_speech`, `unavailable`,
// `permission`, `failed`; `stop` cancela a escuta em curso.
class SpeechRecognitionChannel {
 public:
  explicit SpeechRecognitionChannel(flutter::BinaryMessenger* messenger);
  ~SpeechRecognitionChannel();

  SpeechRecognitionChannel(const SpeechRecognitionChannel&) = delete;
  SpeechRecognitionChannel& operator=(const SpeechRecognitionChannel&) = delete;

 private:
  void HandleMethodCall(
      const flutter::MethodCall<flutter::EncodableValue>& call,
      std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result);

  // Recebe na thread da UI o resultado que a thread de escuta postou.
  static LRESULT CALLBACK WindowProc(HWND hwnd, UINT message, WPARAM wparam,
                                     LPARAM lparam);

  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>> channel_;
  std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> pending_;
  std::thread worker_;
  HANDLE cancel_event_ = nullptr;
  HWND message_window_ = nullptr;
};

#endif  // RUNNER_SPEECH_RECOGNITION_CHANNEL_H_
