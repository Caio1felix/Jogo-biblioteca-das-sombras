class_name FolkloreData
extends RefCounted
## Entidades do folclore brasileiro: falas, pistas e explicações. Todo texto narrativo do visitante vive aqui.

const ENTITIES := {
	"caipora": {
		"display": "Caipora",
		"legend": "A Caipora protege a mata e os bichos; sua sombra nunca acompanha o corpo, e ela cobra fumo de quem passa.",
		"clue": "A sombra está projetada para o lado contrário da lâmpada, afastada do corpo e torta. Cabelo ruivo-fogo, olhos esverdeados. Cheiro de fumo de corda e mato molhado.",
		"lines": [
			"Boa noite. Não vim caçar nada, só buscar o livro. Mas... você não tem um pedacinho de fumo de corda por aí?",
			"Os bichos aqui dentro estão calados demais. Sou eu quem cuida deles — e dos livros, às vezes.",
			"Minha sombra ficou pra trás no corredor. Ela sempre foi mais curiosa do que eu.",
			"Trouxe a ficha do livro e uma folha seca de oferenda. Pode ficar com ela, é de coração.",
			"Se alguém aqui maltratar a mata, o caminho de volta some. Vim só conferir se está tudo em ordem.",
		],
	},
	"curupira": {
		"display": "Curupira",
		"legend": "O Curupira tem os pés virados para trás para confundir quem tenta seguir suas pegadas, e protege as florestas.",
		"clue": "As pegadas molhadas de folhas apontam para a entrada, mas ele veio pela saída: calcanhares voltados para a frente. Cabelo vermelho, orelhas pontudas, sorriso de dentes demais.",
		"lines": [
			"Vim pelo corredor... ou será que estou indo? Aqui dentro as trilhas sempre se enrolam.",
			"Se alguém perguntar, entrei de costas. É tradição lá da minha família.",
			"Ouvi um assobio na mata... quer dizer, nas estantes. No fundo é tudo mata.",
			"Por que olha tanto pro chão? Meus pés estão no lugar certo. Só apontam pro outro lado.",
			"Me seguiram até aqui, mas as pegadas levaram todo mundo pra longe. Boa noite!",
		],
	},
	"matinta": {
		"display": "Matinta Perera",
		"legend": "A Matinta Perera é uma velha que vira ave agourenta à noite; seu assobio pede café ou fumo na manhã seguinte.",
		"clue": "Um assobio agudo acompanha cada frase. Uma ave negra pousa no ombro e some quando se pisca. Ela pede café e fumo 'para amanhã cedinho'.",
		"lines": [
			"Boa noite, meu filho... Guarda um café quente pra mim amanhã cedinho que eu passo pra buscar. Matinta... Perera...",
			"Prometa um punhado de fumo de manhã e eu deixo a biblioteca dormir em paz.",
			"Você ouviu aquele assobio? Foi a minha garganta... ou foi o vento? Matinta... Perera...",
			"Quem esquece a promessa do café vira o assobio da noite seguinte. Eu só aviso.",
			"Esse livro é pra uma neta que mora longe, lá onde só os pássaros chegam.",
		],
	},
	"saci": {
		"display": "Saci-Pererê",
		"legend": "O Saci-Pererê é um moleque de uma perna só, carapuça vermelha e cachimbo, que viaja em redemoinhos e esconde objetos.",
		"clue": "Um pequeno redemoinho de poeira gira ao lado dele e bagunça os papéis. Carapuça vermelha, cachimbo aceso, só uma perna visível. Ri baixinho.",
		"lines": [
			"Opa! Quase derrubei sua caneta num redemoinho. Foi sem querer... mais ou menos. Hihi!",
			"Alguém viu minha carapuça? Sem ela eu não consigo entregar nem devolver nada.",
			"Peneira na porta? Eu, hein, tô fora! Carimba logo que eu devolvo tudo antes da meia-noite.",
			"Seu dia foi corrido? O meu foi de um pé só!",
			"Aquele sumiço do grampeador na sexta passada? Foi um vento. Dos meus.",
		],
	},
	"boitata": {
		"display": "Boitatá",
		"legend": "O Boitatá é a cobra de fogo que castiga quem queima os campos; seus olhos enormes brilham como tochas.",
		"clue": "Os olhos refletem uma luz alaranjada e a temperatura do balcão sobe. O monitor reflete um contorno incandescente. Escamas na pele do pescoço, brasas flutuando.",
		"lines": [
			"Que frio aqui dentro... Pra mim isso é uma fogueira acesa. Esqueci um campo pegando fogo.",
			"Meus olhos são sensíveis à claridade. As luzes daqui queimam menos que as lá de casa.",
			"Tem fósforo? Brincadeira. Eu já nasci com o meu.",
			"Cuidado com quem queima o mato. Eu cuido do que a chama esquece.",
			"Você não está com calor? Deve ser impressão. Pode me olhar nos olhos, não tenha medo.",
		],
	},
}

const STUDENT_LINES := [
	"Boa noite! Vim retirar {book}. Prova de {course} amanhã cedo, prometo cuidar bem.",
	"Dizem que o Saci anda pelo bloco C, mas eu só quero {book} e voltar pra casa.",
	"Minha avó, lá do interior do Ceará, não deixa a gente assobiar de noite. Aqui eu arrisco: preciso de {book}.",
	"Passei a tarde estudando e quase fui trancado. Dá pra liberar {book} antes de apagarem a luz?",
	"Ouvi dizer que quem acende fumo na mata deixa um pouco pra Caipora. Eu deixo recado no mural, é mais seguro.",
	"Sou do curso de {course}. {book} é pro trabalho de Folclore Brasileiro, lenda do Curupira e tudo.",
	"Fim de semestre, né? {book} está reservado no meu nome.",
	"Na minha cidade o redemoinho é o Saci passando. Aqui só tem ar-condicionado.",
	"Meu professor mandou ler {book}. Ele disse que lê tudo à luz de vela, por causa do Boitatá.",
	"Só vim devolver o sono e pegar {book}. Boa noite, bibliotecário!",
]

const SUSPICIOUS_LINES := [
	"É rápido, só carimba logo. Já passei do horário e o coordenador tá esperando.",
	"Esqueci a carteirinha nova, mas tá tudo certo. A matrícula é essa mesma.",
	"Pode confiar, tá tudo em ordem. Se demorar, a Matinta me pega no caminho de casa!",
	"Meu colega disse que nem precisa conferir tudo... não é?",
	"Eu juro que o livro é meu. Quer dizer, é do meu nome. Quer dizer... {book}, né?",
	"Tô com pressa, o Curupira tá me seguindo — brincadeira! Mas tô com pressa mesmo.",
]

const HUMAN_CLUES := [
	"Postura relaxada, sombra alinhada com a lâmpada, voz estável. Passos compatíveis com as pegadas no piso.",
	"Respira normalmente e tem reflexo normal no vidro do monitor. Nenhum assobio, nenhum calor fora do comum.",
	"Mochila pesada, olheiras de estudante. A sombra acompanha cada movimento do corpo.",
	"Mãos frias, nervosismo comum de fim de semestre. As pegadas molhadas do corredor coincidem com o calçado.",
]

## Entidades que podem aparecer em cada noite (a primeira é a "estrela" do dia).
static func entities_for_day(day: int) -> Array:
	match day:
		2: return ["caipora"]
		3: return ["curupira", "caipora"]
		4: return ["matinta", "saci", "curupira"]
		5: return ["boitata", "matinta", "saci", "caipora", "curupira"]
	return []

static func entity_count_for_day(day: int) -> int:
	return [0, 1, 2, 2, 3][clampi(day - 1, 0, 4)]

static func entity_line(entity_id: String, rng: RandomNumberGenerator) -> String:
	var lines: Array = ENTITIES[entity_id]["lines"]
	return lines[rng.randi_range(0, lines.size() - 1)]

static func entity_clue(entity_id: String) -> String:
	return ENTITIES[entity_id]["clue"]

static func entity_name(entity_id: String) -> String:
	return ENTITIES[entity_id]["display"]

static func entity_legend(entity_id: String) -> String:
	return ENTITIES[entity_id]["legend"]

static func student_line(book_title: String, course: String, suspicious: bool, rng: RandomNumberGenerator) -> String:
	var pool: Array = SUSPICIOUS_LINES if suspicious else STUDENT_LINES
	var line: String = pool[rng.randi_range(0, pool.size() - 1)]
	return line.format({"book": book_title, "course": course})

static func human_clue(rng: RandomNumberGenerator) -> String:
	return HUMAN_CLUES[rng.randi_range(0, HUMAN_CLUES.size() - 1)]
