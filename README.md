# ☢ Memória Radioativa

> **Projeto educacional** desenvolvido para fins de ensino e aprendizagem.
> Não tem finalidade comercial.

Jogo da memória em Flutter criado para alunos do **3º ano do curso técnico em Informática**.
O objetivo é praticar programação de forma divertida: o aluno joga, lê o código,
entende como funciona e depois personaliza o próprio jogo.

## 🎯 Objetivos educacionais

- Conhecer a estrutura de um app Flutter (widgets, árvore de componentes e `main.dart`).
- Entender a diferença entre `StatelessWidget` e `StatefulWidget`, e como o `setState` atualiza a tela.
- Trabalhar com listas, objetos (classes) e a lógica de comparação de pares.
- Praticar o embaralhamento de dados com `shuffle` e `Random`.
- Usar temporizador (`Timer`), atrasos (`Future.delayed`) e animações (`TweenAnimationBuilder`, `AnimationController`).
- Construir uma interface responsiva com `LayoutBuilder` e `GridView`.
- Exercitar a leitura e a personalização de código de outra pessoa.

## 🎮 Como o jogo funciona

- O tabuleiro tem **20 peças**: 10 personagens, com **2 peças de cada**.
- O jogador vira duas peças por jogada. Se forem iguais, o par fica marcado. Se não, elas viram de volta.
- As peças são **embaralhadas a cada nova rodada**.
- Ao achar todos os pares aparece a mensagem **"VOCÊ VENCEU!"** com o botão **"Jogar novamente"**.
- O painel mostra jogadas, tempo, pares encontrados e o recorde da sessão.
- Cada personagem tem uma **atitude**, exibida na faixa inferior quando a peça é virada.
- O visual usa **cores radioativas** (verde, ciano, magenta, amarelo e laranja neon).

## 🚀 Como rodar (VS Code)

1. Instale o Flutter SDK e as extensões **Flutter** e **Dart** no VS Code. Confirme com `flutter doctor`.
2. Em outra pasta, crie um projeto novo: `flutter create memoria_radioativa`
3. Copie para dentro dele, substituindo o que já existir, estes itens deste zip:
   - `lib/main.dart`
   - a pasta `test/`
   - os arquivos `pubspec.yaml` e `analysis_options.yaml`
4. No terminal, dentro do projeto: `flutter pub get`
5. Rode: `flutter run` (escolha Chrome, Windows ou um emulador Android).

> Este zip traz só o código-fonte. As pastas de plataforma (android, ios, web...)
> são geradas pelo próprio `flutter create` no passo 2.

## 🗂 Estrutura

Todo o código do app está em um único arquivo, `lib/main.dart`, dividido em blocos comentados:

| Bloco | O que contém |
|---|---|
| Cores radioativas | Constantes de cor usadas no app |
| Modelos | Classes `Personagem` e `Carta`, e a lista `personagens` |
| App | `MemoriaApp`, com tema e tela inicial |
| Tela do jogo | `JogoPage`, com a lógica (embaralhar, virar, comparar, vitória) e o layout |
| Widgets | `Estatistica`, `CartaWidget` (com animação 3D) e `DialogoVitoria` |

## ✏️ Atividades sugeridas para a turma

1. Trocar nomes, atitudes, emojis e cores na lista `personagens`.
2. Adicionar mais pares e ajustar o tabuleiro.
3. Criar níveis de dificuldade (por exemplo, mudando o tempo que as peças ficam viradas).
4. Salvar o recorde de forma permanente.
5. Adicionar efeitos sonoros.

Para personalizar uma peça, edite a lista no começo do `lib/main.dart`:

```dart
Personagem('Nome', 'Atitude', '🙂', kCiano),
```

## 📝 Créditos

- Projeto educacional gerado com o apoio do Claude (Anthropic).
- Autor(es) / turma / instituição: *preencha aqui*.