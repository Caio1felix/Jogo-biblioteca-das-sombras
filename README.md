# Biblioteca das Sombras (Godot 4.3+)

Jogo de suspense folclórico: você é o bibliotecário do último turno. Confira RG, matrícula e ficha do livro,
cruze os dados no UNIFOR-OS e carimbe **APROVADO** ou **REJEITADO** — mas nem todo visitante é humano.

## Como abrir
1. Abra o **Godot 4.3 ou superior** → *Import* → selecione `project.godot`.
2. Aguarde a importação dos assets (primeira vez) e aperte **F5**.

## Controles (remapeáveis em *Controles e acessibilidade*)
`A` aprovar • `R` rejeitar • `E` computador • `1–4` documentos • `ESPAÇO` avançar • `F` pular caminhada • `ESC` fechar terminal
`+ / − / 0` zoom do cenário • `F11` tela cheia

## Estrutura
```
scenes/main.tscn            Nó raiz (Main)
scripts/main.gd             Máquina de estados: troca telas e aplica as regras
scripts/autoload/           GameSettings (teclas, zoom, volumes) • AudioDirector (música, ambiência, SFX)
scripts/core/               Lógica pura (sem UI)
  hash_table.gd             Tabela Hash (CPF)
  red_black_tree.gd         Árvore Rubro-Negra (matrícula)
  dependency_graph.gd       Grafo de dependências + ordenação topológica
  br_documents.gd           CPF/ISBN com dígitos verificadores
  book_catalog.gd           Acervo (ISBN, código de barras, ABNT)
  student_registry.gd       Cadastro (Hash + RB-Tree)
  document_auditor.gd       Valida RG→Matrícula→Cadastro→Catálogo→Exemplar
  case_factory.gd           Gera alunos válidos, fraudes e entidades por noite
  folklore_data.gd          Falas, pistas e lendas (Caipora, Curupira, Matinta, Saci, Boitatá)
  shift_texts.gd            Jornal, protocolo e diretrizes
  game_session.gd           Estado da partida, relógio e paciência
scripts/ui/                 UiKit, GameScreen (base), ZoomLayer, HudBar, DialogueBubble,
                            DocumentTray, ComputerTerminal, DecisionPanel, ResultPopup
scripts/characters/         VisitorPortrait (busto no balcão) • VisitorWalker (corpo inteiro no mapa)
scripts/screens/            Title, Options, Briefing, Arrival, Service, DayEnd, Ending, GameOver
assets/sprites/bust|walk    13 personagens (8 alunos + 5 entidades)
assets/audio                Música de suspense (loop 72 s), ambiência, SFX
tools/                      Geradores procedurais (Python + Pillow + numpy)
```

## Regenerar assets
```
python3 tools/gen_sprites.py    # sprites e ícones
python3 tools/gen_audio.py      # música, ambiência e SFX (OGG via ffmpeg, se disponível)
```

## Pistas por entidade
| Noite | Entidade | Pista visual / comportamental |
|---|---|---|
| 2 | Caipora | sombra torta e afastada do corpo; cabelo ruivo; pede fumo |
| 3 | Curupira | orelhas pontudas, dentes demais, pés para trás (mapa); cabelo vermelho |
| 4 | Matinta Perera | ave negra no ombro, assobio, pede café "para amanhã" |
| 4 | Saci-Pererê | carapuça vermelha, cachimbo, redemoinho de poeira, uma perna só |
| 5 | Boitatá | olhos/contorno alaranjados, escamas no pescoço, brasas |
