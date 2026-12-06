SET NAMES utf8mb4;

DROP TABLE IF EXISTS aulas, contatos, dicas, planos, usuarios;

CREATE TABLE usuarios (
  id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  login VARCHAR(50) NOT NULL UNIQUE,
  senha CHAR(64) NOT NULL,
  nome VARCHAR(255) NOT NULL,
  plano VARCHAR(50) NULL
);

CREATE TABLE dicas (
  id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  titulo VARCHAR(255) NOT NULL,
  conteudo TEXT NOT NULL
);

CREATE TABLE planos (
  id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(50) NOT NULL,
  aulas_por_semana INT NOT NULL,
  preco DECIMAL(10,2) NOT NULL,
  descricao VARCHAR(255) NOT NULL,
  destaque BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE aulas (
  id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  usuario VARCHAR(50) NOT NULL,
  titulo VARCHAR(255) NOT NULL,
  data DATETIME NOT NULL,
  status ENUM('agendada', 'confirmada', 'cancelada') NOT NULL DEFAULT 'agendada',
  CONSTRAINT fk_aulas_usuarios FOREIGN KEY (usuario) REFERENCES usuarios (login)
);

CREATE TABLE contatos (
  id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(255) NOT NULL,
  email VARCHAR(255) NOT NULL,
  telefone VARCHAR(50) NOT NULL,
  plano VARCHAR(50) NULL,
  mensagem TEXT NULL,
  data DATETIME NOT NULL
);

INSERT INTO usuarios (login, senha, nome, plano) VALUES ('aluno', SHA2('1234', 256), 'Aluno', 'Essencial');

INSERT INTO dicas (titulo, conteudo) VALUES
('Verb To Be', 'O verbo **to be** significa __ser__ ou __estar__. No presente, ele muda conforme o sujeito.\n\n# Conjugação\n- **I** am\n- **You / We / They** are\n- **He / She / It** is\n\n# Exemplos\n- I **am** a student. (Eu sou estudante.)\n- She **is** at home. (Ela está em casa.)\n\n# Negativa e pergunta\nNa negativa, acrescente **not**: I am __not__ tired.\nNa pergunta, inverta a ordem: **Are** you ready?'),
('Simple Past', 'O **Simple Past** fala de ações que __começaram e terminaram__ no passado.\n\n# Verbos regulares\nGanham **-ed** no final:\n- work → work**ed**\n- play → play**ed**\n\n# Verbos irregulares\nTêm forma própria, que precisa ser memorizada:\n- go → **went**\n- eat → **ate**\n- see → **saw**\n\n# Negativa e pergunta\nUse **did** e o verbo volta para a __forma base__:\n- I **didn''t** go.\n- **Did** you see it?'),
('Present Continuous', 'Usado para ações que estão acontecendo __agora__.\n\n# Estrutura\n**to be** + verbo com **-ing**\n\n# Exemplos\n- I **am studying** English.\n- They **are watching** a movie.\n\n# Palavras que costumam acompanhar\n- __now__\n- __right now__\n- __at the moment__'),
('Artigos A e An', '**A** e **an** significam __um__ ou __uma__. A escolha depende do **som** da palavra seguinte, não da letra.\n\n# Use a\nAntes de som de __consoante__:\n- **a** book\n- **a** university (som de "iu")\n\n# Use an\nAntes de som de __vogal__:\n- **an** apple\n- **an** hour (o h é mudo)'),
('Preposições In, On e At', '**In**, **on** e **at** indicam __tempo__ e __lugar__, cada uma com seu uso.\n\n# Para tempo\n- **at** para horários: at 7 o''clock\n- **on** para dias e datas: on Monday, on May 5th\n- **in** para meses, anos e períodos: in July, in 2026, in the morning\n\n# Para lugar\n- **at** para pontos: at the bus stop\n- **on** para superfícies: on the table\n- **in** para espaços fechados: in the room'),
('False Friends', 'Falsos cognatos são palavras __parecidas com o português__, mas com outro significado.\n\n# Cuidado com estas\n- **actually** = na verdade (não "atualmente", que é __currently__)\n- **pretend** = fingir (não "pretender", que é __intend__)\n- **push** = empurrar (não "puxar", que é __pull__)\n- **parents** = pais (não "parentes", que é __relatives__)'),
('Present Perfect', 'O **Present Perfect** liga o __passado ao presente__.\n\n# Estrutura\n**have/has** + particípio\n\n# Exemplos\n- I **have visited** London.\n- She **has finished** her homework.\n\n# Palavras comuns\n- __already__\n- __yet__\n- __ever__ / __never__'),
('Futuro com Will e Going To', 'Os dois falam do __futuro__, mas com intenções diferentes.\n\n# Will\nDecisões na hora e previsões:\n- I **will** call you later.\n\n# Going to\nPlanos já decididos:\n- We **are going to** travel in July.'),
('Comparativos', 'Usados para __comparar__ duas coisas.\n\n# Palavras curtas\nGanham **-er** + __than__:\n- tall → tall**er** than\n\n# Palavras longas\nUsam **more** + __than__:\n- **more** expensive than\n\n# Irregulares\n- good → **better**\n- bad → **worse**'),
('Superlativos', 'Indicam o __maior grau__ entre vários.\n\n# Estrutura\n- **the** + palavra + **-est**: the tall**est**\n- **the most** + palavra longa: the **most** beautiful\n\n# Irregulares\n- good → **the best**\n- bad → **the worst**'),
('Do e Does', '**Do** e **does** são auxiliares do __presente simples__.\n\n# Quando usar\n- **does** com __he, she, it__\n- **do** com os demais\n\n# Exemplos\n- **Do** you like coffee?\n- She **doesn''t** work on Sundays.'),
('Some e Any', 'Os dois significam __algum__ ou __alguns__.\n\n# Some\nEm frases __afirmativas__ e ofertas:\n- I have **some** friends here.\n- Would you like **some** tea?\n\n# Any\nEm __negativas__ e __perguntas__:\n- I don''t have **any** money.\n- Do you have **any** questions?'),
('Much, Many e A Lot Of', 'Todos indicam __quantidade__.\n\n# Many\nCom coisas __contáveis__:\n- **many** books\n\n# Much\nCom coisas __incontáveis__:\n- **much** water\n\n# A lot of\nServe para os dois:\n- **a lot of** people\n- **a lot of** time'),
('Phrasal Verbs Comuns', '**Phrasal verbs** são verbos + partícula com __sentido novo__.\n\n# Exemplos do dia a dia\n- **wake up** = acordar\n- **give up** = desistir\n- **look for** = procurar\n- **turn on** = ligar\n- **find out** = descobrir'),
('Can e Could', 'Falam de __habilidade__ e __pedidos__.\n\n# Can\nHabilidade no presente:\n- I **can** swim.\n\n# Could\nHabilidade no passado e pedidos educados:\n- I **could** run fast when I was a kid.\n- **Could** you help me?'),
('Pronomes Possessivos', 'Indicam a __quem pertence__ algo.\n\n# Antes do substantivo\n- **my**, **your**, **his**, **her**, **our**, **their**\n- This is **my** car.\n\n# Sozinhos\n- **mine**, **yours**, **his**, **hers**, **ours**, **theirs**\n- The car is **mine**.'),
('There Is e There Are', 'Significam __há__ ou __existe__.\n\n# There is\nPara o __singular__:\n- **There is** a cat on the sofa.\n\n# There are\nPara o __plural__:\n- **There are** two books on the table.'),
('Saudações e Despedidas', 'Formas comuns de __cumprimentar__ e __se despedir__.\n\n# Saudações\n- **Hi** / **Hello**\n- **Good morning** (manhã)\n- **How are you?**\n\n# Despedidas\n- **Bye** / **See you later**\n- **Have a nice day!**\n- **Take care!**'),
('Números Ordinais', 'Indicam __ordem__ ou __posição__.\n\n# Os primeiros são irregulares\n- 1st → **first**\n- 2nd → **second**\n- 3rd → **third**\n\n# Depois, ganham -th\n- 4th → four**th**\n- 10th → ten**th**\n\nSão usados em __datas__: May **5th**.'),
('Dias da Semana', 'Em inglês, os dias da semana começam com __letra maiúscula__.\n\n# Os dias\n- **Monday** (segunda)\n- **Tuesday** (terça)\n- **Wednesday** (quarta)\n- **Thursday** (quinta)\n- **Friday** (sexta)\n- **Saturday** (sábado)\n- **Sunday** (domingo)\n\nUse **on**: __on Monday__.');

INSERT INTO planos (nome, aulas_por_semana, preco, descricao, destaque) VALUES
('Essencial', 1, 149, 'Para começar no seu ritmo', FALSE),
('Intensivo', 2, 259, 'Mais prática para evoluir rápido', TRUE),
('Fluente', 3, 349, 'Para acelerar a fluência', FALSE);

INSERT INTO aulas (usuario, titulo, data, status) VALUES
('aluno', 'Conversação: apresentações pessoais', '2026-10-20 14:00:00', 'confirmada'),
('aluno', 'Gramática: Simple Past', '2026-10-22 10:00:00', 'agendada'),
('aluno', 'Listening: músicas em inglês', '2026-10-27 16:30:00', 'agendada');
