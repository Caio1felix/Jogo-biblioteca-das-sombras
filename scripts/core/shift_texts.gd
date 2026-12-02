class_name ShiftTexts
extends RefCounted
## Textos do Jornal Universitário, protocolo e diretrizes de cada noite.

const DAY_NAMES := ["Segunda-feira", "Terça-feira", "Quarta-feira", "Quinta-feira", "Sexta-feira"]

const HEADLINES := [
	"Biblioteca reforça conferência de empréstimos no fechamento",
	"Relatos de pegadas na área restrita intrigam vigilantes",
	"Funcionários relatam rastros que terminam diante das estantes",
	"Assobios são ouvidos mesmo após o desligamento das luzes",
	"Reflexos estranhos aparecem nos monitores do campus",
]

const TEXTS := [
	"A direção solicita atenção redobrada à ordem dos documentos. O RG deve corresponder ao cartão de matrícula; a matrícula precisa estar ativa no cadastro; a ficha catalográfica deve corresponder ao exemplar requisitado.\n\nO sistema registrou tentativas de empréstimo com códigos de barras inexistentes. Não libere obras com dados divergentes.",
	"A equipe de limpeza encontrou folhas úmidas no corredor, embora as janelas estivessem fechadas. Um visitante relatou ter visto uma figura acompanhada por uma sombra deslocada.\n\nNova orientação: observe a sombra do visitante e a relação entre o corpo e a luz. Há relatos associados à Caipora, protetora da mata, que cobra fumo de quem passa.",
	"Pegadas foram encontradas apontando para dentro e para fora ao mesmo tempo. O vigilante afirma que uma pessoa caminhava com os pés voltados para trás.\n\nNova orientação: observe os pés e a direção das marcas no piso. O arquivo cita a lenda do Curupira, de cabelos vermelhos, que confunde quem tenta segui-lo.",
	"O plantão da madrugada recebeu ligações com assobios vindos de salas vazias. Uma funcionária ouviu seu nome ser chamado do lado de fora, mas não havia ninguém. Papéis voaram sem vento.\n\nNova orientação: considere assobios, aves negras, redemoinhos de poeira e promessas de 'café para amanhã'. Há referências à Matinta Perera e ao Saci-Pererê.",
	"Na última noite da semana, monitores exibiram reflexos alaranjados que não correspondiam à iluminação. A temperatura do corredor oscilou sem motivo.\n\nNova orientação: observe olhos brilhantes, reflexos, sombras e sinais de calor. As ocorrências finais lembram relatos do Boitatá, a cobra de fogo. Não confie apenas na documentação perfeita.",
]

const DAILY_DIRECTIVES := [
	"Nenhuma anomalia paranormal foi relatada oficialmente. A prioridade é a integridade dos registros.",
	"Olhe a sombra do visitante. Uma sombra deslocada pode ser mais importante do que uma assinatura válida.",
	"Compare a direção dos pés com as pegadas. Não confunda uma pose estranha com simples pressa.",
	"Escute a fala e observe aves, assobios e redemoinhos. Quem pede 'café para amanhã' não é cliente.",
	"O reflexo pode revelar o que a aparência esconde. Uma ficha perfeita não garante que o visitante seja humano.",
]

static func day_name(day: int) -> String:
	return DAY_NAMES[clampi(day - 1, 0, 4)]

static func headline(day: int) -> String:
	return HEADLINES[clampi(day - 1, 0, 4)]

static func journal(day: int) -> String:
	return TEXTS[clampi(day - 1, 0, 4)]

static func rules(day: int) -> String:
	return "PROTOCOLO PERMANENTE\n1. RG: nome, CPF válido, assinatura e fotografia do visitante.\n2. Matrícula: titular igual ao RG, curso e situação ATIVA no cadastro.\n3. UNIFOR-OS: CPF pela Tabela Hash ou matrícula pela Árvore Rubro-Negra.\n4. Acervo: título, ISBN, código de barras e referência ABNT (SOBRENOME, Nome. Título. Cidade: Editora, ano.).\n5. Exemplar em boas condições e igual ao reservado pelo aluno.\n6. Observe comportamento, sombra, pés, reflexo e sons.\n\nDIRETRIZ DO DIA\n" + DAILY_DIRECTIVES[clampi(day - 1, 0, 4)]
