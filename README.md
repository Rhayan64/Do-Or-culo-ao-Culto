# Do Oráculo ao Culto

Jogo educacional em **Godot 4.3+** (GDScript, renderer Compatibility) sobre a história da computação, em 5 fases.
Sem imagens ou áudios externos: toda a interface é construída por código.

## Como abrir
1. Abra o Godot 4.3 ou superior → *Importar* → selecione `project.godot`.
2. Aperte **F5**. A cena principal é `scenes/menu.tscn`.
3. O progresso é salvo em `user://progresso.cfg`. No menu, "Liberar todas as fases" ajuda a testar.

## Fases
| Fase | Tema | Mecânica |
|---|---|---|
| 1 O Oráculo | Leibniz, binário, I Ching | Tabela dos 8 trigramas (linha inteira = 1, partida = 0) e porta da caverna: senha aleatória de 4 trigramas em binário; errou, sorteia outra; acertou, a porta se abre |
| 2 Poesias? | Ada Lovelace, Babbage | Ordenar cartões perfurados para "programar" uma expressão (3 desafios) |
| 3 Verdadeiro ou Falso | Boole, Shannon, Hopper | Demo série/paralelo/inversor + 5 circuitos: encaixar AND/OR/NOT para abrir a porta |
| 4 A Guerra | Turing | Operar uma máquina de Turing (inversor) e controlar o cabeçote para decifrar 3 mensagens |
| 5 O Culto | Von Neumann, Ritchie, Thompson, Torvalds | Memória com malloc/free e fragmentação (16 blocos); pipeline lavar/secar/passar; escalonador de 2 CPUs com chegadas, prazos e troca de contexto |

## Estrutura
```
project.godot
scenes/            menu, level1..5, ending (cenas mínimas; a UI nasce nos scripts)
scripts/autoload/game.gd    progresso, troca de cenas, lista de fases
scripts/level_base.gd       moldura comum, diálogos, etapas, tela de fase concluída
scripts/ui/ui.gd            helpers de interface e cores
scripts/ui/cutscene.gd      cenas animadas: cenário + personagens + balões de fala
scripts/ui/portrait.gd      retrato estilo Hades: entra deslizando, escurece quando o outro fala
scripts/ui/guide_face.gd    rosto do personagem-guia durante o jogo
scripts/ui/characters.gd    cadastro dos personagens (nome, cor, arquivo do retrato)
retratos/                   retratos (personagens/) e scripts-fonte em fonte/
scripts/ui/scene_art.gd     19 cenários desenhados por código
scripts/levels/levelN.gd    cada fase
```

## Como editar
- **Textos da história**: `intro_lines` e `outro_lines` em `_configure()` de cada `levelN.gd` (formato `["Quem fala", "Texto"]`).
- **Dificuldade**:
  - Fase 1: `TRIGRAMAS` e `TAM_SENHA` (tamanho da senha).
  - Fase 2: lista `_puzzles` em `_register_steps()`.
  - Fase 3: `_make_puzzles()`.
  - Fase 4: `MESSAGES` (palavra, deslocamento).
  - Fase 5: `STAGE_TIME`, `TOTAL_LOADS`, `TIME_LIMIT` (pipeline) e `MEM_EVENTS`/`HEAP_SIZE` (memória) e `SCH_TASKS` (escalonador, 2 CPUs).
- **Nome do jogo**: `config/name` em `project.godot` e o título em `scripts/menu.gd`.
- Para criar uma fase nova: copie uma `levelN.gd`, implemente `_configure()` e `_register_steps()`, crie a cena e inclua em `Game.LEVELS`.

## Decisões de design
- Fase 2: o exemplo `(8x(7+2÷(12+78)))` não bate com os passos listados (dividir *por 2* a soma). Usei `8 × (7 + (12 + 78) ÷ 2) = 416`, que segue exatamente os 4 passos.
- Fase 3: mantive Boole e Grace Hopper e acrescentei Claude Shannon na narração, que foi quem ligou a álgebra de Boole a circuitos. Troque os textos se preferir.
- Fase 4: as mensagens usam cifra de César com chaves diferentes (analogia à Enigma, que mudava de configuração).

## Cenas e balões
`intro_lines` e `outro_lines` de cada fase são listas de quadros:
```
{"bg": "study", "cast": ["leibniz", "bouvet"], "who": "leibniz", "text": "...", "place": "Hannover, 1701"}
```
- `bg`: cenário (ver `scene_art.gd`); `cast`: personagens em cena; `who`: quem fala (vazio = narração em legenda);
  `place`: faixa com local e data. Quadros seguidos com o mesmo `bg`/`cast` continuam na mesma cena.
- Durante o jogo, o personagem da fase (`guide_id`) aparece num balão com as instruções e reage a acertos e erros.
- Os retratos vêm do pacote `retratos_hades`; o Bouvet foi gerado no mesmo estilo (`retratos/fonte/gerar_bouvet.py`). Guardião, Oráculo e Demônio do Tempo foram gerados por `retratos/fonte/gerar_extras.py`.
- Novo personagem: coloque `nome.png` em `retratos/personagens/` e adicione uma entrada em `characters.gd`. Novo cenário: crie `_s_nome()` e registre no `match` de `scene_art.gd`.

## História (roteiro de Dotô)
O fio condutor é o Inspetor Temporal, chamado de Dotô (`protagonista`), que persegue John Napier e o Demônio do Tempo pelas cinco fases, guiado pelo Oráculo. O prólogo está no começo de `intro_lines` da fase 1; o confronto final e o epílogo estão no fim de `outro_lines` da fase 5. Os minigames não dependem da história: para mudar os diálogos, edite apenas as listas `intro_lines`/`outro_lines`. O cenário `guardians` (Sala dos Guardiões) está em `scene_art.gd`.
