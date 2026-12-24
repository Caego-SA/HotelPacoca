// Abre o jogo exportado no Chrome e reprova se algo der errado:
//   1. na exportação de teste, o robô joga 3 dias e o progresso precisa continuar salvo ao recarregar;
//   2. na exportação que vai ao ar, o jogo precisa abrir sem erros.
//
// Exporte "Web teste" e "Web" antes e rode com: node testes/navegador.js
// Precisa do pacote playwright. CANAL=chrome usa o Chrome instalado no computador.

const fs = require("fs");
const http = require("http");
const path = require("path");
const { chromium } = require("playwright");

const RAIZ = path.join(__dirname, "..", "construido");
const LIMITE_ROBO = 480_000;
const LIMITE_ABRIR = 90_000;
const RUIDO = /AudioContext was not allowed to start|GPU stall due to ReadPixels/;
const TIPOS = {
	".html": "text/html",
	".js": "text/javascript",
	".wasm": "application/wasm",
	".png": "image/png",
};

function servir() {
	const servidor = http.createServer((pedido, resposta) => {
		const caminho = decodeURIComponent(new URL(pedido.url, "http://local").pathname);
		const arquivo = path.join(RAIZ, caminho);
		if (!arquivo.startsWith(RAIZ + path.sep) || !fs.existsSync(arquivo) || !fs.statSync(arquivo).isFile()) {
			resposta.writeHead(404).end();
			return;
		}
		resposta.writeHead(200, { "Content-Type": TIPOS[path.extname(arquivo)] ?? "application/octet-stream" });
		fs.createReadStream(arquivo).pipe(resposta);
	});
	return new Promise((pronto) => servidor.listen(0, "127.0.0.1", () => pronto(servidor)));
}

/** Abre uma página que guarda o que o jogo escreve e avisa no primeiro erro. */
async function abrir(contexto, endereco, nome) {
	const pagina = await contexto.newPage();
	const linhas = [];
	const esperas = new Set();
	let erro = null;

	const conferir = () => {
		for (const espera of esperas) espera();
	};
	const falhar = (texto) => {
		erro ??= new Error(texto);
		conferir();
	};
	pagina.on("console", (mensagem) => {
		const texto = mensagem.text();
		linhas.push(texto);
		// Sem um clique, o navegador segura o som e avisa várias vezes.
		if (!RUIDO.test(texto)) console.log(`[${nome}] ${texto}`);
		if (mensagem.type() === "error") falhar(`erro no console: ${texto}`);
		conferir();
	});
	pagina.on("pageerror", (e) => falhar(`erro na página: ${e.message}`));
	pagina.on("crash", () => falhar("a página travou"));

	const linha = (padrao, limite) =>
		new Promise((pronto, recusar) => {
			const terminar = (acao, valor) => {
				clearTimeout(relogio);
				esperas.delete(espera);
				acao(valor);
			};
			const espera = () => {
				const achada = linhas.find((l) => padrao.test(l));
				if (erro) terminar(recusar, erro);
				else if (achada) terminar(pronto, achada);
			};
			const relogio = setTimeout(
				() => terminar(recusar, new Error(`${padrao} não apareceu em ${limite / 1000} s`)),
				limite,
			);
			esperas.add(espera);
			espera();
		});

	await pagina.goto(endereco);
	return {
		pagina,
		linha,
		semErros() {
			if (erro) throw erro;
		},
	};
}

async function testarRobo(contexto, base) {
	const jogo = await abrir(contexto, `${base}/teste/index.html`, "robô");
	await jogo.linha(/^ROBO jogo salvo: nenhum/, LIMITE_ABRIR);
	await jogo.linha(/^ROBO terminou/, LIMITE_ROBO);
	const fim = await jogo.linha(/^ROBO dia 3 fim: .*salvo=true/, 1000);
	const moedas = fim.match(/caixa=(\d+)/)[1];
	// O navegador grava os arquivos do jogo alguns instantes depois.
	await jogo.pagina.waitForTimeout(2000);
	jogo.semErros();
	await jogo.pagina.close();

	const outra = await abrir(contexto, `${base}/teste/index.html`, "recarga");
	const salvo = await outra.linha(/^ROBO jogo salvo: /, LIMITE_ABRIR);
	if (!salvo.endsWith(`${moedas} moedas`)) throw new Error(`esperava ${moedas} moedas, mas veio "${salvo}"`);
	await outra.pagina.close();
}

async function testarPublicado(contexto, base) {
	const jogo = await abrir(contexto, `${base}/web/index.html`, "publicado");
	await jogo.linha(/^Godot Engine v/, LIMITE_ABRIR);
	// A página do Godot retira o aviso de carregamento quando o jogo começa.
	await jogo.pagina.waitForFunction(
		() => {
			const aviso = document.getElementById("status");
			return aviso === null || getComputedStyle(aviso).visibility === "hidden" || aviso.offsetParent === null;
		},
		null,
		{ timeout: LIMITE_ABRIR },
	);
	await jogo.pagina.waitForTimeout(5000);
	jogo.semErros();
	await jogo.pagina.close();
}

async function main() {
	const servidor = await servir();
	const base = `http://127.0.0.1:${servidor.address().port}`;
	// Sem placa de vídeo, o Chrome desenha pelo processador.
	const navegador = await chromium.launch({
		channel: process.env.CANAL || undefined,
		args: ["--use-angle=swiftshader", "--enable-unsafe-swiftshader"],
	});
	try {
		// Cada teste tem o próprio contexto, então um não vê o jogo salvo do outro.
		// A tela é pequena porque, sem placa de vídeo, desenhar é o que mais demora.
		const novo = () => navegador.newContext({ viewport: { width: 320, height: 180 } });
		await Promise.all([testarRobo(await novo(), base), testarPublicado(await novo(), base)]);
		console.log("O jogo passou no navegador.");
	} finally {
		await navegador.close();
		servidor.close();
	}
}

main().catch((erro) => {
	console.error(`FALHOU: ${erro.message}`);
	process.exitCode = 1;
});
