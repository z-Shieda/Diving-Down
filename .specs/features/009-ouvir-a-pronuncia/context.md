# 009 Ouvir a pronúncia Context

**Gathered:** 2026-11-16
**Spec:** `.specs/features/009-ouvir-a-pronuncia/spec.md`
**Status:** Discussing

---

## Feature Boundary

Ouvir a pronúncia das palavras em japonês com voz sintetizada, offline (voz do sistema). Roteiro aprovado em 2026-11-12, user: "Ouvir a pronúncia"; fila: "009 ouvir a pronúncia (voz sintetizada, offline)".

---

## Implementation Decisions

Respostas de 2026-11-16 (AskUserQuestion), nas palavras da usuária:

### Onde aparece o botão de ouvir
- Revisão de cartões, Lições, Aba Kana e Lista de cartões. user: "Revisão de cartões,Lições,Aba Kana,Lista de cartões"

### Quando toca
- Só quando a usuária aperta o botão; nada toca sozinho. user: "Só no botão (Recomendado)"

### Idiomas
- Só decks e conteúdo em japonês têm voz. user: "Só japonês"

### Velocidade
- Um botão fala na velocidade normal; um segundo botão (tartaruga) fala devagar. user: "Normal + botão lento (Recomendado)"

### Revisão
- O botão de ouvir só aparece depois que a resposta é mostrada. user: "Só depois da resposta (Recomendado)"

### Cartões de kanji
- A voz fala as leituras on, depois as kun, depois a palavra de exemplo (ex.: 日 → "にち、じつ。ひ、か。きょう"). user: "Leituras e exemplo (Recomendado)"

### Sem voz japonesa no aparelho
- Ao apertar o botão, aviso dizendo que falta a voz japonesa e como instalá-la naquele sistema (Android ou Windows). user: "Aviso com passo a passo (Recomendado)"

### っ/ッ pequeno e ー
- Sem botão neles; só os kana com som próprio têm voz. user: "Sem botão neles (Recomendado)"

---

## Deferred Ideas

- Voz em inglês e português (fora: user: "Só japonês").
- Tocar sozinho ao mostrar a resposta (fora: user: "Só no botão (Recomendado)").
