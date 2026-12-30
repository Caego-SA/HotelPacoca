# Hotel Paçoca

Jogo 3D de navegador em que você cuida de um hotel para cães, gatos, pássaros e hamsters. Feito em Godot 4.8 com GDScript.

O visual é low poly facetado, com arte gratuita: cães e gatos do [Quaternius](https://quaternius.com) (CC0), pessoas da [Microsoft Rocketbox](https://github.com/microsoft/Microsoft-Rocketbox) (MIT) e móveis da [Kenney](https://kenney.nl) (CC0). Pássaros, hamsters, pelagens, poses, sons, música, pisos e prédio foram feitos para o jogo.

**Jogar:** https://caego-sa.github.io/HotelPacoca/

## Controles

| Tecla | Ação |
| --- | --- |
| WASD ou setas | Andar |
| E ou espaço | Cuidar: comida, água, banho, remédio, clínica, aula, limpeza, separar, carinho |
| Q | Pegar o pet pela guia, ou deixá-lo no lugar |
| R | Dar um petisco ou biscoito, depois de liberado |
| T | Dar um sachê, feito na fábrica |
| F | Encerrar o dia, quando tudo estiver pronto |
| Esc ou P | Pausar |
| 1, 2 e 3 | Ar do hotel: esfriar, desligar e aquecer |
| M | Ligar ou desligar o som |

## Água

Uma vez por dia, entre as refeições, cada pet fica com sede e o pote de água do espaço dele esvazia. O jogador enche o pote com E, sem gastar suprimentos, e o pet vai até lá beber. Como a comida, a água só é servida no próprio espaço, e deixar o pet esperando derruba a satisfação. O tratador e o comedouro automático também servem água.

## Temperatura

O hotel esquenta ou esfria aos poucos, conforme o tempo lá fora, e os pets ficam bem entre 19 e 25 °C. Fora disso, a satisfação de todos cai, mais depressa quanto mais longe. O jogador controla o ar pelas teclas 1, 2 e 3 ou pelos botões no canto da tela. O ar é forte: esquecido ligado, ele passa do ponto. A preparação do dia mostra a previsão. No parque, ao ar livre, a temperatura do hotel não conta. Cada dia começa agradável, com o ar desligado.

## Noites e estadias longas

Do dia 2 em diante, alguns pets, de qualquer espécie, ficam de 2 a 4 dias. Eles pagam uma diária por dia, dormem no próprio espaço e acordam com novos pedidos, sem passar pela recepção. Entre um dia e o seguinte, o hotel escurece por 1 minuto. A ronda com a lanterna anda sozinha até o jogador assumir os passos. Alguns pets acordam com pesadelo, sede ou frio, e a casa também chama, pelo telefone ou pela torneira: atender com E deixa o pet mais satisfeito ao amanhecer ou rende moedas, e deixar passar não custa nada. O botão "Pular para a manhã" adianta o amanhecer. O jogo é salvo no fim do dia e de novo ao amanhecer.

## Jogos salvos

Cabem 4 jogos salvos, cada um com seu hotel. A tela de título mostra o dia, o nível e as moedas de cada um. "Recomeçar" substitui só aquele jogo. Na preparação do dia, "Trocar de jogo" salva e volta à tela de título.

## Expansão

O prédio tem lugar para 8 espaços. Com todos abertos, a partir do nível 7, a **ala das caminhas** abre uma passagem na parede oeste e dá lugar a mais 4 espaços, comprados um a um. Com a casa cheia, 12 pets passam o dia e até 6 dormem no hotel.

A partir do nível 8, o terreno ao lado pode ser comprado. Ele abre uma passagem na parede leste, dá mais uma vaga de funcionário e recebe três anexos:

- **Escola de adestramento (nível 9):** os pets pedem aulas, dadas por você ou pelo adestrador (nível 10). Cada aula ensina um truque, e a terceira forma o pet, que não se estranha com mais ninguém.
- **Parque dos pets (nível 12):** um segundo lugar para brincar, longe da área comum.
- **Fazenda (nível 20, 3.000 moedas):** fica depois do parque. Tem ovos, leite, lã, horta, trufas, carnes de boi, frango e porco, peixes, milho e trigo, cada um colhido uma vez por dia com E. A colheita vai no carrinho até a distribuição, e o trigo passa antes pelo moinho, que faz a farinha. Tudo entregue rende 500 moedas no fim do dia; o que fica no carrinho não rende.
- **Fábrica (nível 20, 3.500 moedas):** fica no fim da fazenda e precisa dela.

## Fábrica

A fábrica usa o que está no carrinho da fazenda. Cada máquina trabalha uma vez por dia, com E, e o que ela faz vai direto para o estoque do hotel. O que passa por ela deixa de ser vendido na distribuição.

| Máquina | Usa | Faz |
| --- | --- | --- |
| Ração | milho e frango | 12 porções de ração |
| Biscoito | farinha e ovos | 6 biscoitos, que agradam 20 pontos em vez dos 12 do petisco (tecla R) |
| Sachê | carne de boi e peixe | 6 sachês, que deixam a felicidade do pet no máximo (tecla T) |

Cada pet ganha até um petisco ou biscoito e um sachê por dia. O que sobra fica para os dias seguintes.

## Táxi

A partir do nível 4, a loja vende o táxi (300 moedas), que busca até 4 pets em casa. Na preparação do dia, o botão "Montar a rota do táxi" abre o mapa da cidade. Quem traça a rota é o jogador: um clique em uma casa manda o táxi buscar aquele pet, e um clique em uma esquina escolhe por onde ele passa, para fugir do trânsito. Cada pet paga 20 moedas, e cada minuto gasta 1 de gasolina. Quem passa até 10 minutos a bordo chega contente, e quem dá uma volta maior chega cansado. O táxi sai quando o hotel abre e volta com todos juntos. Os outros pets chegam com os tutores, como sempre. Cada pet mora sempre na mesma casa, e o trânsito muda todo dia.

## Máquina de carinho

A partir do nível 6, a loja vende a máquina de carinho (250 moedas), que fica na área comum. Ela chama um pet por vez para a almofada, e uma mão de luva faz 3 carinhos seguidos nele, sem a pausa que o jogador espera entre um e outro. Cada um vale o mesmo que o do jogador e entra na conta dos 3 por dia de cada pet: quem já ganhou algum recebe só os que faltam. O pet continua a brincar enquanto isso. Ela ocupou o lugar da máquina de carrinho: quem tinha comprado uma ficou com a outra.

## Aspirador robô

A partir do nível 5, a loja vende o aspirador robô (350 moedas). Ele sai da base, ao lado do banho, limpa sozinho o xixi e o cocô do chão e do banheiro dos pets e volta. Não cobra salário nem ocupa vaga de funcionário, mas é mais lento que o auxiliar de limpeza.

## Pássaros e hamsters

O viveiro (nível 6) e a toca (nível 9) são compras que trazem espécies novas. Pássaros e hamsters comem sementes, têm mobília e banheiro próprios no espaço em que ficam e convivem entre si, mas se estranham com cães e gatos. O hamster não precisa de banho e passeia dentro de uma bolinha.

## Depois do nível 10

O hotel continua a crescer até o nível 20. A clínica veterinária (nível 11) traz as vacinas e, com novas compras, pets doentes, emergências com tempo contado e um veterinário para contratar. Um pet doente contamina, na área comum, quem não está com a vacina em dia. A sala de castração (nível 14), que não depende da clínica, fica ao lado da recepção. A castração é feita uma vez em cada cão ou gato: ele descansa com o colar de proteção, sem banho nem brincadeira, e depois suja menos e, se for territorial, deixa de se estranhar com os da mesma espécie. A partir do nível 12, cada dia oferece um desafio com aposta e prêmio.

## Código

Na tela de preparação do dia, o botão "Código" abre um campo para digitar. O código `hotel` leva o hotel ao nível 100 e libera de graça as melhorias, as salas, os espaços e os enfeites. As moedas, o dia e o álbum não mudam.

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
| `scripts/aspirador.gd` | O aspirador robô: o corpo, o caminho até a sujeira e a volta à base |
| `scripts/rota.gd`, `cidade.gd`, `taxi.gd` | O táxi: as contas da rota, o mapa em que ela é traçada e o carro |
| `scripts/mapa.gd` | O cenário, os obstáculos e o lugar da cama, da comida e do banheiro em cada espaço |
| `scripts/fazenda.gd` | A fazenda: os animais, as plantações, o moinho, a distribuição e o carrinho |
| `scripts/fabrica.gd` | A fábrica: o galpão, as três máquinas e os paletes |
| `scripts/interface.gd`, `baloes.gd` | As telas e os balões de pedido |
| `scripts/personagens.gd` | Os modelos, as pelagens, a coleira e as animações de pets e pessoas |
| `scripts/pequenos.gd` | O corpo e as animações dos pássaros e hamsters, feitos em código |
| `arte/` | Os modelos, com suas licenças, e os shaders das pelagens e das faces planas |
| `scripts/efeitos.gd`, `tutor.gd` | Partículas, chuva e os tutores que trazem os pets |
| `scripts/icone.gd` | Ícones de moedas e suprimentos |
| `scripts/som.gd` | Música, efeitos e a opção de silenciar |
| `ferramentas/` | Programas que criam os sons, os pisos, as partículas, os retratos do álbum e os personagens (este precisa do Blender) |
| `testes/` | Verificações das regras, um robô que joga sozinho e o teste no navegador |

O navegador só aceita o modo gráfico Compatibility e GDScript (o Godot 4 não exporta C# para a web).
