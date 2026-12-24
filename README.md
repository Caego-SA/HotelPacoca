# Hotel Paçoca

Jogo 3D de navegador em que você cuida de um hotel para cães e gatos. Feito em Godot 4.8 com GDScript.

Os modelos 3D são dos pacotes gratuitos Cube Pets, Mini Characters e Furniture Kit, da [Kenney](https://kenney.nl) (licença CC0). Sons, música, pisos e prédio foram feitos para o jogo.

**Jogar:** https://caego-sa.github.io/HotelPacoca/

## Controles

| Tecla | Ação |
| --- | --- |
| WASD ou setas | Andar |
| E ou espaço | Cuidar: comida, banho, remédio, limpeza, separar, carinho |
| Q | Pegar o pet pela guia, ou deixá-lo no lugar |
| R | Dar um petisco, depois de liberado |
| F | Encerrar o dia, quando tudo estiver pronto |
| Esc ou P | Pausar |
| M | Ligar ou desligar o som |

## Desenvolvimento

Abra a pasta no Godot 4.8 e aperte F5. Para rodar os testes:

```
godot --headless --import
godot --headless -s res://testes/testes.gd
```

Para ver o robô jogar 3 dias no Chrome (precisa do Node e do pacote `playwright`):

```
mkdir -p construido/web construido/teste
godot --headless --export-release "Web"
godot --headless --export-release "Web teste"
node testes/navegador.js
```

Cada envio para `main` roda os dois testes e, se passarem, publica o jogo no GitHub Pages.

| Arquivo | O que tem |
| --- | --- |
| `scripts/regras.gd` | Preços, tempos e fórmulas. Comece por aqui para ajustar o equilíbrio |
| `scripts/objetivos.gd` | Os objetivos que se renovam e suas metas |
| `scripts/partida.gd` | O que o jogador possui, o nível, as compras e o salvamento |
| `scripts/hotel.gd` | O andamento do dia e as regras dos cuidados |
| `scripts/pet.gd`, `jogador.gd`, `funcionario.gd` | Os personagens |
| `scripts/mapa.gd` | O cenário e os obstáculos |
| `scripts/interface.gd`, `baloes.gd` | As telas e os balões de pedido |
| `arte/` | Os modelos da Kenney, com suas licenças, e as pelagens (`pelo_*.png`) |
| `scripts/efeitos.gd`, `tutor.gd` | Partículas, chuva e os tutores que trazem os pets |
| `scripts/icone.gd` | Ícones de moedas e suprimentos |
| `scripts/som.gd` | Música, efeitos e a opção de silenciar |
| `ferramentas/` | Programas que criam os sons, os pisos, as partículas e os retratos do álbum |
| `testes/` | Verificações das regras, um robô que joga sozinho e o teste no navegador |

O navegador só aceita o modo gráfico Compatibility e GDScript (o Godot 4 não exporta C# para a web).
