# Hotel Paçoca

Jogo 3D de navegador, em Godot 4.8 e GDScript, sobre cuidar de um hotel para cães, gatos, pássaros e hamsters. O [README](README.md) explica os controles e o que há em cada arquivo.

## Regras do projeto

- **Publicar só com o "ok" do Caego.** Todo envio para `main` põe o jogo no ar. Trabalhe em um branch, abra um pull request e mostre o resultado (imagens ou áudios) antes de juntar.
- **Escreva em português:** código, comentários, textos do jogo, commits e pull requests.
- **Só GDScript e o modo Compatibility.** O Godot 4 não exporta C# para a web, e o navegador não aceita os outros modos gráficos. A exportação não usa threads nem extensões.
- **Sem custo.** Use arte e sons de uso livre (CC0, como os da [Kenney](https://kenney.nl)) ou feitos para o jogo, e guarde a licença junto dos arquivos. Meshy e Tripo foram descartados pelo preço.
- **Os jogos salvos precisam continuar valendo.** Ao mudar o que `Partida.para_dados()` grava, faça `Partida.de_dados()` aceitar os formatos anteriores, com um valor padrão para cada campo novo, e acrescente um teste com um jogo salvo antigo.
- **Preços, tempos e fórmulas ficam em `scripts/regras.gd`,** não espalhados pelo código.

## Testar

Rode antes de cada commit que mexa no jogo:

```
godot --headless --import
godot --headless -s res://testes/testes.gd
```

- O `--import` é necessário em uma cópia nova e sempre que entrar ou mudar um arquivo de arte ou som.
- Depois de editar um script, `godot --headless --check-only -s res://scripts/ARQUIVO.gd` aponta erros em menos de um segundo.
- Ao mudar o equilíbrio, compare as linhas `semente` e `14 dias` que os testes imprimem, antes e depois.

Para mudanças em telas, cenário, som, salvamento ou exportação, teste também no navegador. O robô (`testes/robo.gd`) joga 3 dias e o teste confere os erros e o jogo salvo:

```
mkdir -p construido/web construido/teste
godot --headless --export-release "Web"
godot --headless --export-release "Web teste"
node testes/navegador.js
```

O GitHub Actions repete os dois testes em cada pull request e antes de publicar.

## Cuidados

- Envie ao git os arquivos `.import` e `.uid` junto com os arquivos que eles acompanham. `.godot/` e `construido/` ficam de fora.
- Os sons e os pisos vêm dos programas em `ferramentas/`. Para mudá-los, altere o programa e gere de novo.
- Não passe o `gdformat` no projeto: ele reescreve todos os scripts.
- Na nuvem não há placa de vídeo, então a fluidez medida ali só serve para comparar duas versões. O som também só pode ser medido, não ouvido: peça ao Caego para ouvir.
