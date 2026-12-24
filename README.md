# Hotel Paçoca

Jogo 3D de navegador em que você cuida de um hotel para cães e gatos. Feito em Godot 4.8 com GDScript.

Esta é a versão de protótipo: as regras já funcionam e a arte ainda são formas simples.

**Jogar:** https://caego-sa.github.io/HotelPacoca/

## Controles

| Tecla | Ação |
| --- | --- |
| WASD ou setas | Andar |
| E ou espaço | Cuidar: comida, banho, remédio, limpeza, separar |
| Q | Pegar o pet pela guia, ou deixá-lo no lugar |
| R | Dar um petisco, depois de liberado |
| F | Encerrar o dia, quando tudo estiver pronto |
| Esc ou P | Pausar |

## Desenvolvimento

Abra a pasta no Godot 4.8 e aperte F5. Para rodar os testes:

```
godot --headless --import
godot --headless -s res://testes/testes.gd
```

Cada envio para `main` roda os testes e publica o jogo no GitHub Pages.

| Arquivo | O que tem |
| --- | --- |
| `scripts/regras.gd` | Preços, tempos e fórmulas. Comece por aqui para ajustar o equilíbrio |
| `scripts/objetivos.gd` | Os objetivos que se renovam e suas metas |
| `scripts/partida.gd` | O que o jogador possui, o nível, as compras e o salvamento |
| `scripts/hotel.gd` | O andamento do dia e as regras dos cuidados |
| `scripts/pet.gd`, `jogador.gd`, `funcionario.gd` | Os personagens |
| `scripts/mapa.gd` | O cenário e os obstáculos |
| `scripts/interface.gd`, `baloes.gd` | As telas e os balões de pedido |
| `testes/` | Verificações das regras e um robô que joga sozinho |

O navegador só aceita o modo gráfico Compatibility e GDScript (o Godot 4 não exporta C# para a web).
