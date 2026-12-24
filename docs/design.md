# Miudoo — design

**Status:** sistema visual vigente. Atualizado em 23/12/2026.
Direção aprovada pelo responsável em 19/12/2026. Estado de telas e aprovações em [roadmap.md](roadmap.md); este documento define o sistema, não o andamento. Logotipo, fontes definitivas e paleta final ainda dependem de validação da marca.

## Intenção

**O universo das pequenas descobertas:** um caderno de descobertas da infância, editorial e afetivo, feito para adultos. Deve transmitir confiança pedagógica, curiosidade e calma — proximidade de álbum de família com ritmo de livro ilustrado contemporâneo. A criança é beneficiária, não usuária da interface. O melhor design ajuda o adulto a guardar o celular.

Referências de princípios (sem copiar layouts, mascotes ou ativos): Duolingo (clareza de progressão e feedback), Flo (relevância contextual), Headspace (ilustração e personalidade), Lovevery (experiências físicas e linguagem editorial).

## Direção artística

- Composição com respiro, hierarquia tipográfica evidente, ilustração autoral com traço e grão de gravura, imperfeições naturais. Identidade adulta e acolhedora, não clínica; evitar dashboard corporativo e brinquedo digital infantil.
- Priorizar, nesta ordem: interação familiar, primeira infância, comunicação e aprendizado, objetos da rotina, imaginação e natureza contextual. O gesto e a relação entre pessoas e objetos explicam a cena antes da leitura. Silhuetas claras, proporções naturais, sobreposição de planos, textura sutil.
- Representar diversidade de tons de pele, corpos e composições familiares. Sem mascote, ilustração plástica ou emoji como identidade.
- **Jardim só onde é progresso:** tela Jardim, resumos explícitos de progresso e celebrações ligadas ao crescimento do jardim. Fora daí, sem metáforas de cultivo nem molduras vegetais automáticas; natureza entra como parte da experiência real. Verde profundo identifica marca, controles e navegação.
- Hoje, Atividade e Explorar compartilham a classificação visual da rotina, adaptando enquadramento e detalhe ao formato. Rotina desconhecida é representada por um livro ilustrado aberto, preservando o nome recebido e o texto acessível independentemente da arte.
- Vocabulário visual: mãos de adultos e bebês, balões de fala, palavras flutuando, móbile, blocos, livro ilustrado, chocalho, pegadas pequenas, estrelinhas de descoberta; sol e lua situam momentos da rotina.

### Cor

Tokens funcionais de papel quente, tinta verde profunda, ação e texto secundário, conforme implementados no aplicativo. Acentos de gravura por contexto: amarelo solar `#F6D98B` (acolhimento, manhã), lilás `#DFD8F2` (despedida, descanso), pêssego `#F5D7C4` (brincar), azul suave `#C9E3EE` (água, descoberta). Terracota clara `#D98968` é cor de ilustração, sem contraste suficiente para texto sobre papel. Estado nunca é comunicado só por cor: sempre acompanhar forma, texto ou ícone.

### Tipografia

Títulos editoriais expressivos e texto funcional legível, com suporte a português e internacionalização. Fontes precisam de licença adequada; a escolha definitiva acompanha a validação da marca. Texto essencial nunca é truncado, e a interface deve acomodar fonte ampliada sem perder conteúdo nem ações.

## Composição e componentes

Superfícies abertas, separadores discretos, espaçamento e tipografia antes de contêineres. Cards só quando agrupam conteúdo independente, nunca como padrão universal nem aninhados. Cantos arredondados moderados e consistentes; sombra apenas para elevação real. Uma ação principal por contexto; ações secundárias discretas e previsíveis. Tokens semânticos para cor, espaçamento, tipografia, raio, movimento e estados — sem valores arbitrários espalhados pelo código.

Antipadrões: gradientes genéricos, glassmorphism, ícones em quadrados coloridos sem função, métricas e badges decorativos de dashboard, telas lotadas, botões concorrentes, identidade diferente a cada tela, controles falsos ou indisponíveis sem explicação.

## Experiência central

Abrir, consultar o necessário, guardar o celular, vivenciar com a criança e registrar. Hoje destaca uma atividade por vez, com trocar, adiar e explorar sempre alcançáveis. Explorar organiza por faixa e momento da rotina. Jornada torna o percurso compreensível sem virar obrigação. Atividade reúne instruções curtas, duração, materiais, cuidados e alternativa, com detalhes e pronúncia sob demanda. Jardim e histórico mostram experiências vividas e repetidas. Retomar de onde parou é sempre possível; nada bloqueia por falta de material, pausa ou ausência de foto.

Instruções críticas de segurança ficam sempre visíveis, nunca em tooltip. Áudio só com controle explícito e transcrição, nunca reprodução inesperada.

## Movimento

Um único conjunto de tokens, o mesmo implementado no código:

| Token | Duração | Uso |
|---|---:|---|
| `brief` | 140 ms | resposta imediata: pressão, seleção |
| `enter` | 240 ms | entrada e transição de conteúdo |
| `settle` | 360 ms | assentamento de cena e abertura após confirmação |
| `drift` | 600 ms | gesto contextual da gravura |
| `bloom` | 1200 ms | celebração e florescimento |

Curvas `easeOut` para movimento geral e `easeOutBack` apenas em celebração. Movimento comunica estado ou significado e nunca atrasa a tarefa: um gesto por vez, sem bloquear ações, sem repetir ao rolar e sem celebrar uma consulta. Celebração somente após a gravação bem-sucedida de uma prática confirmada, limitada a 1,6 s, sem som automático, sem excesso de confete, sem bloquear a tela nem avançar sozinha, sempre com resultado equivalente em texto. Com movimento reduzido, apresentar a composição estática final imediatamente.

## Linguagem e progresso

Tom próximo, claro, respeitoso e não culpabilizante: “Vamos experimentar?”, “No ritmo de vocês”, “Experiência vivida”. Evitar “seu filho está atrasado”, “não perca sua sequência”, “garanta fluência” e qualquer promessa de inteligência ou proficiência. Sem ranking, punição, vidas, streak, contagem regressiva ou comparação entre crianças; dias sem prática não geram cobrança nem fazem o jardim morrer. Cada prática confirmada, inclusive repetida, gera mudança visível descrita em texto, mesmo após o florescimento — sem apresentar a planta como medida de habilidade.

## Acessibilidade e estados

WCAG 2.2 AA como referência de contraste e acessibilidade, complementada pelas diretrizes do Android. Alvos de toque de pelo menos 48 dp, ampliação de texto até 200%, leitor de tela com ordem de foco e rótulos semânticos corretos, foco visível, movimento reduzido respeitado. Não depender de áudio, cor ou gesto único. Testar textos longos e localização.

Prever e desenhar os estados reais: carregamento, vazio, erro, offline, permissão negada, sucesso e recuperação — cada um orientando a próxima ação. Espera é anunciada uma vez; falha preserva a escolha e oferece tentar de novo; sem cuidados ou instruções completos, a atividade não é oferecida como se estivesse pronta.

Privacidade na interface: explicar por que cada dado é pedido, permitir pular o opcional, tornar exportação e exclusão encontráveis, não expor nome, foto ou idade da criança em notificações e pedir permissões em contexto, sem padrões manipulativos.

## Critérios de revisão

Antes de aprovar uma tela, conferir em render real (não mockup): objetivo claro em poucos segundos; hierarquia e ação principal; coerência com tokens e identidade; ausência de ornamentação genérica; legibilidade e acessibilidade (fonte padrão e 200%, larguras estreitas e típicas, TalkBack, foco, movimento reduzido, áreas seguras, teclado); estados reais de erro, vazio e recuperação; utilidade fora da tela; respeito ao ritmo familiar. Registrar dispositivo, revisão e evidência antes e depois de correções. Interromper a aprovação se houver barreira aos cuidados de segurança ou progresso gerado por mera consulta.
