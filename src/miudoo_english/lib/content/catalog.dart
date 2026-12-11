import '../models/learning.dart';

const helloLesson = Lesson(
  id: 'hello',
  title: 'Hello, baby',
  objective: 'Cumprimentar em inglês e distinguir um convite de uma exigência de resposta.',
  concept:
      'Nesta proposta, a fala do adulto é um convite à interação. '
      'A experiência não depende de o bebê repetir uma palavra. '
      'Aprender a expressão e escolher como usá-la são conhecimentos diferentes.',
  expressions: [
    Expression('Hello, baby.', 'Olá, bebê.'),
    Expression("I’m here.", 'Estou aqui.'),
  ],
  question: 'Você quer comunicar “Estou aqui”. Qual expressão escolheria?',
  choices: ['Hello, baby.', 'I’m here.', 'Goodbye.'],
  correctIndex: 1,
  feedback: '“I’m here” comunica presença. “Hello” inicia um cumprimento; “goodbye” é uma despedida.',
  recallPrompt: 'Como você diria “Estou aqui” em inglês?',
  answer: "I'm here",
  hint: 'Começa com “I’m”…',
  application:
      'Escolha um momento em que seja possível dar atenção à criança. '
      'Experimente “Hello, baby” e “I’m here”, sem pedir que ela repita. '
      'Não há materiais nem duração obrigatória.',
  prenatalApplication:
      'Sozinho ou com outro responsável, ensaie “Hello, baby” e “I’m here”. '
      'Pense em uma oportunidade futura para usar essas expressões. Não é necessário falar com o bebê antes do nascimento.',
);

const invitationLesson = Lesson(
  id: 'invitation',
  title: 'Um convite, sem cobrança',
  objective: 'Escolher uma fala curta e reconhecer que a participação da criança não é um teste.',
  concept:
      'O adulto pratica o idioma, mas não precisa transformar a interação em exercício '
      'para a criança. Nesta proposta, observar o contexto e poder parar fazem parte do planejamento.',
  expressions: [
    Expression('Hello again.', 'Olá de novo.'),
    Expression('Here we are.', 'Aqui estamos.'),
  ],
  question:
      'Qual escolha corresponde à proposta de uma interação sem cobrança?',
  choices: [
    'Exigir uma palavra antes de terminar.',
    'Falar e permitir que o momento siga sem repetição.',
    'Contar quantas palavras o bebê acertou.',
  ],
  correctIndex: 1,
  feedback: 'A proposta é praticar a fala do adulto, sem avaliar ou exigir uma resposta da criança.',
  recallPrompt: 'Como você diria “Olá de novo” em inglês?',
  answer: 'Hello again',
  hint: 'Hello…',
  application:
      'Em outra oportunidade apropriada, experimente “Hello again”. '
      'Não transforme o momento em avaliação. Você pode encerrar ou adaptar.',
  prenatalApplication:
      'Ensaie “Hello again” e converse com outro responsável sobre a diferença '
      'entre convidar para uma interação e exigir uma resposta.',
);

const presenceLesson = Lesson(
  id: 'presence',
  title: 'Pequenas palavras de presença',
  objective: 'Relacionar uma expressão curta à intenção de estar presente.',
  concept:
      'Escolher poucas expressões permite concentrar a prática do adulto em seu uso. '
      'Quantidade de frases não é medida de qualidade da experiência nem de aprendizagem da criança.',
  expressions: [
    Expression('Here we are.', 'Aqui estamos.'),
    Expression('Hello again.', 'Olá de novo.'),
  ],
  question: 'Qual expressão comunica “Aqui estamos”?',
  choices: ['Here we are.', 'Goodbye.', 'Hello again.'],
  correctIndex: 0,
  feedback: '“Here we are” significa “Aqui estamos”. “Hello again” é um novo cumprimento.',
  recallPrompt: 'Escreva em inglês: “Aqui estamos”.',
  answer: 'Here we are',
  hint: 'Here we…',
  application:
      'Retome uma expressão em um momento apropriado. Priorize a atenção à criança; '
      'não tente completar uma lista de falas.',
  prenatalApplication:
      'Ensaie as duas expressões. Imagine uma situação futura para cada uma, '
      'sem estabelecer uma obrigação de uso.',
);

const rehearsalLesson = Lesson(
  id: 'rehearsal',
  title: 'Antes do primeiro encontro',
  objective: 'Preparar um pequeno repertório e combinar expectativas entre responsáveis.',
  concept:
      'A preparação pré-nascimento é uma aprendizagem própria do adulto. '
      'O ensaio não exige interação com a criança nem comprova qualquer efeito sobre ela.',
  expressions: [
    Expression('Hello, little one.', 'Olá, pequenino / pequenina.'),
    Expression("I'm here.", 'Estou aqui.'),
  ],
  question: 'O que caracteriza esta preparação pré-nascimento?',
  choices: [
    'Verificar se o bebê aprendeu.',
    'Ensaiar o inglês e planejar oportunidades futuras.',
    'Garantir bilinguismo com frases diárias.',
  ],
  correctIndex: 1,
  feedback: 'O ensaio prepara o responsável. Não permite avaliar a criança nem prometer resultados.',
  recallPrompt: 'Como você diria “Estou aqui”?',
  answer: "I'm here",
  hint: 'I’m…',
  application:
      'Faça um ensaio individual ou entre responsáveis. Adapte a fala para um '
      'momento futuro, sem exigir resposta da criança.',
  prenatalApplication:
      'Reserve um momento para ensaiar. Se quiser, combine com outro responsável '
      'como vocês gostariam de compartilhar pequenas expressões. Não é necessário comprar materiais.',
);

const journeys = [
  Journey(
    id: 'first-conversations',
    title: 'Primeiras conversas\nem inglês',
    subtitle: 'Poucas palavras. Presença de verdade.',
    objective: 'Compreender e usar pequenas expressões, aprendendo a convidar para interações sem cobrar respostas.',
    phase: null,
    chapters: [
      Chapter(
        'Encontrar sua voz',
        'Significado, intenção e primeiros ensaios.',
        [helloLesson, invitationLesson],
      ),
      Chapter('Estar presente', 'Recuperar e combinar o que você aprendeu.', [
        presenceLesson,
      ]),
    ],
  ),
  Journey(
    id: 'before-arrival',
    title: 'Antes de\nvocê chegar',
    subtitle: 'Preparar a voz, acolher possibilidades.',
    objective: 'Ensaiar um repertório inicial e refletir sobre como compartilhar o inglês depois do nascimento.',
    phase: FamilyPhase.prenatal,
    chapters: [
      Chapter(
        'Preparar o encontro',
        'Uma experiência própria de quem espera.',
        [rehearsalLesson],
      ),
    ],
  ),
];

Lesson lessonById(String id) =>
    journeys.expand((j) => j.lessons).firstWhere((l) => l.id == id);
