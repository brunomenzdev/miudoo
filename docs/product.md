# Miudoo — produto

**Status:** visão vigente, enxuta. Atualizado em 23/12/2026.
**Escopo de entrega:** o corte da v1.0 está em [scope-v1.md](scope-v1.md) e ainda depende de aprovação final do responsável; este documento não autoriza implementação, coleta de dados nem distribuição. Estado e marcos em [roadmap.md](roadmap.md).

## O que é

Miudoo é aprendizagem familiar conduzida pelo adulto: o responsável usa o aplicativo para preparar e conduzir atividades no mundo real, e a criança participa **sem tela**. A primeira oferta é o Miudoo English — introduzir inglês nas rotinas da família (acordar, banho, refeições, brincadeira, despedida), sem curso para a criança no celular e sem substituir ensino formal ou acompanhamento profissional.

**Princípio central:** a tecnologia fica nas mãos dos responsáveis; a aprendizagem acontece no mundo real.

**Assinatura proposta:** Pequenas lições. Grandes descobertas. A marca Miudoo é provisória até validação jurídica (busca fonética e parecer nas jurisdições relevantes).

## Público

Famílias brasileiras com crianças pequenas. A prioridade inicial é **6 meses a 3 anos**, com adultos de inglês intermediário ou com certa fluência — é o público da v1.0 proposta (6–35 meses). Cobertura desde o nascimento, idades maiores, responsáveis não fluentes e outras disciplinas são **direção de longo prazo**, não promessa da primeira versão. Quem estiver fora da faixa atendida encontra uma mensagem honesta de lacuna, não um catálogo vazio.

## Como funciona

- A unidade educacional é a **atividade**: objetivo, o que fazer, por que fazer, duração, materiais, alternativas, cuidados e sinais para interromper, tudo numa ficha só. O adulto consulta o necessário, guarda o celular e vivencia com a criança.
- A unidade de progresso é cada **prática confirmada** pelo responsável, inclusive repetição. Abrir, consultar ou ler uma ficha nunca gera progresso nem recompensa.
- Uma **sugestão por vez**, orientada por fase, histórico e disponibilidade, sempre com trocar, adiar e explorar o catálogo. A faixa etária orienta a sugestão sem bloquear o acesso; nenhum conteúdo depende de a criança demonstrar uma habilidade.
- Apoio em três níveis (direto, expressões da rotina, passo a passo), com frase em inglês, tradução e áudio de referência quando disponível. O aplicativo não mede nem recompensa o uso do apoio nem a fluência do responsável.
- Progresso visível sem pressão: jardim e histórico mostram as experiências vividas e repetidas. Sem ranking, vidas, punição, sequência de dias (streak), comparação entre crianças ou notificação culpabilizante. Pausas não apagam conquistas. A evolução não mede inteligência, proficiência nem desenvolvimento.

Não prometemos aumento de QI, fluência garantida, precocidade ou superioridade entre crianças.

## Conteúdo

Conteúdo é o ativo central e só entra em uso com família após **revisão humana qualificada**: autor identificado, revisor independente competente na disciplina e na faixa etária, fontes, direitos, cuidados de segurança e sinais de parada registrados. Rascunho, inclusive gerado com ajuda de IA, não é conteúdo publicável. Correção e retirada de atividade precisam ser possíveis sem invalidar o progresso já registrado. As regras detalhadas estão em [requirements/content.md](requirements/content.md).

## Privacidade

Privacidade desde a concepção e melhor interesse da criança: dados mínimos, finalidade clara, sem perfil público infantil, sem publicidade comportamental, sem venda de dados, sem telemetria com conteúdo pessoal e sem enviar dados identificáveis de crianças a modelos externos por padrão. Exportação, exclusão e revogação são direitos da família, não recursos pagos. As regras estão em [requirements/family-privacy.md](requirements/family-privacy.md); o enquadramento jurídico (LGPD, ECA Digital) ainda precisa de parecer antes de qualquer uso real.

## Modelo comercial (hipótese)

Assinatura familiar é a hipótese principal, com acesso gratuito a conteúdo selecionado. Preço, canal, plataforma piloto e o que exatamente é pago **não estão validados** e não fazem parte da v1.0 proposta, que é gratuita. Nenhuma cobrança antes de catálogo pago com profundidade, cadência comprovada e preço testado com famílias reais. Desenho atual em [requirements/commercial.md](requirements/commercial.md).

## Fora do escopo

Gestão de sono, fraldas, vacinação e alimentação; prontuário, diagnóstico e terapia; monitoramento de marcos de desenvolvimento; rede social familiar; jogos digitais para a criança; ranking de desenvolvimento. Novas disciplinas (outros idiomas, xadrez, música, leitura, matemática, computação desplugada, ciência, finanças) são direção futura, cada uma exigindo metodologia e revisão próprias — não entram por extensibilidade de código.

## Hipóteses abertas

A evidência atual é o relato do fundador, que buscou orientação para introduzir inglês na rotina e encontrou dicas dispersas sem fio condutor. Não há observação de outras famílias, recorrência comprovada nem disposição a pagar. As perguntas que a v1.0 precisa responder, nesta ordem:

1. **Problema compartilhado.** Outros adultos com inglês intermediário também procuram uma sequência, ou já organizam sozinhos as ideias disponíveis (vídeos, redes sociais, concorrentes de rotina guiada)?
2. **Sugestão guiada × catálogo.** Uma sugestão que considera fase, histórico e avaliação ajuda a escolher e a adaptar o plano quando o dia muda — melhor do que consultar o mesmo catálogo por conta própria, sem tirar autonomia? É o experimento AV-01: cinco adultos do público prioritário, cenários fictícios em papel, sem crianças nem dados reais, sujeito a autorização do responsável pelo protocolo e pela coleta. Se o catálogo igualar ou superar a versão guiada, o destaque da recomendação é redesenhado antes de investir em personalização.
3. **Continuidade.** A orientação ajuda a voltar depois de uma pausa, ou só a montar o plano inicial? Famílias retornam na semana seguinte?
4. **Conteúdo produzível.** Quanto custa, em tempo e dinheiro, produzir uma atividade revisada de verdade — e esse custo cabe num preço plausível frente às alternativas?
5. **Sustentação comercial.** O que faria uma família pagar e renovar: conteúdo novo, profundidade, histórico? Só se responde depois das anteriores, com famílias reais.

Critérios de sucesso, interrupção e medição do piloto estão em [scope-v1.md](scope-v1.md) e [requirements/commercial.md](requirements/commercial.md). Um ensaio com adultos não valida uso em família, retenção nem pagamento.

## Critério de coerência

Uma funcionalidade precisa ajudar a escolher, conduzir, repetir ou acompanhar experiências de aprendizagem da criança. Se não contribui para isso, sua inclusão deve ser questionada.
