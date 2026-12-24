# Miudoo — escopo proposto da v1.0

**Status:** proposta aguardando aprovação final do responsável. Atualizado em 23/12/2026.
A fase 1 autorizada em 23/12/2026 é organização (tag, limpeza de documentação e CI mínima, sem mudar comportamento do app); ela **não** aprova este corte nem autoriza uso com famílias, coleta de dados reais ou distribuição. Em conflito, este documento vence [product.md](product.md); as regras detalhadas e seus IDs vivem em [requirements/](README.md). Estado atual em [roadmap.md](roadmap.md).

## Definição proposta

**v1.0 = piloto fechado, gratuito, local-first, Android, uma criança.** O objetivo é provar o loop central — escolher, conduzir fora da tela, confirmar, voltar na semana seguinte — com conteúdo revisado de verdade. Conta, sincronização e cobrança são decisão posterior, justificada ou não pela evidência do piloto.

Público: responsáveis no Brasil, inglês intermediário ou com certa fluência, criança de **6 a 35 meses** (3 fases). Fora dessa faixa: mensagem de lacuna e lista de espera, sem prometer cobertura inexistente.

## Entra

- **Conteúdo revisado**, com profundidade para cerca de 4 semanas: meta de ~8 atividades distintas por fase (~24 no total), rotinas variadas, cada uma com autor, revisor independente (fase e inglês), fontes, direitos, cuidados e sinais de parada registrados. Se a capacidade editorial não der, corta-se fase — nunca revisão. Regras em [requirements/content.md](requirements/content.md).
- **Loop enxuto:** onboarding em até 3 perguntas (apelido opcional, fase manual ou mês/ano opcional, tempo e apoio), primeira atividade em menos de 2 minutos; uma sugestão por vez com trocar, adiar e explorar; instruções nos três apoios; frase, tradução e áudio de referência validados em aparelhos reais, com texto sempre disponível; confirmar e repetir prática; avaliação opcional de uma pergunta; histórico simples; jardim com 4 marcos; meta semanal flexível. Regras em [requirements/experience.md](requirements/experience.md).
- **Lembrete local opt-in**, no máximo 1 por dia, sem culpa e sem expor dados da criança na notificação.
- **Local-first, sem conta:** dados no aparelho, exportação e importação testadas, exclusão local, aviso claro de que desinstalar pode apagar o progresso. Política de privacidade e termos reais, parecer LGPD/ECA Digital proporcional a esse desenho e marca validada juridicamente antes do piloto. Regras em [requirements/family-privacy.md](requirements/family-privacy.md).
- **Suporte real mínimo:** canal de contato, sinalizar atividade, processo documentado de suspensão e retirada de conteúdo, responsável nomeado e tempo de resposta interno.
- **Medição do piloto desenhada antes de começar:** consentimento de pesquisa, dados agregados, nenhum dado identificável de criança. Sem desenho de medição compatível com a privacidade, o piloto não gera evidência.

## Não entra (congelar, não apagar)

Conta familiar, convites e papéis, sincronização, múltiplas crianças ou adultos; assinatura, cobrança, restauração e saída do pagante; iOS e web; outras disciplinas e idades fora de 6–35 meses; IA generativa ou conversacional; painel editorial próprio; sementes e conquistas expandidas, estatísticas e filtros pagos; exportação familiar complexa e automação de retenção por inatividade; push de servidor; foto ou voz da criança; marketplace.

O servidor de teste e os fluxos de família, assinatura simulada e ajuda remota que já existem no repositório são **experimento fora do caminho crítico**: não vão no binário da v1.0 e o simulador não será promovido a backend. Se um dia entrarem, será como serviço de produção desenhado para isso, com decisão própria do responsável.

## Gates antes de qualquer família usar

Nenhum gate é opcional e nenhum é substituído por simulação:

1. **Conteúdo:** 100% das atividades do piloto com autor, revisão independente, fontes e direitos registrados. Rascunho não entra.
2. **Privacidade e jurídico:** parecer sobre LGPD e ECA Digital para o desenho local-first, política de privacidade e termos publicados, marca validada.
3. **Segurança do conteúdo:** processo de sinalização, suspensão e retirada operando, com responsável nomeado.
4. **Release:** um único app de produção (sem caminho legado nem resíduos de ensaio no binário), assinatura própria, CI verde em máquina limpa e o artefato testado sendo o release. Detalhes em [architecture.md](architecture.md) e [development.md](development.md).
5. **Acessibilidade:** TalkBack e áudio em inglês ouvidos em aparelhos reais, fonte ampliada, movimento reduzido e foco verificados nas jornadas principais. Critérios em [design.md](design.md).
6. **Medição:** protocolo do piloto aprovado, com consentimento e coleta mínima definidos.

## Critérios de saída e de parada

Os marcos M0–M4 e seus critérios estão em [roadmap.md](roadmap.md). Resumo dos critérios que encerram ou redirecionam o esforço:

- Catálogo sozinho iguala ou supera a sugestão guiada no teste de escolha (M0) → redesenhar o destaque da recomendação antes de investir em personalização.
- Custo de produzir conteúdo revisado inviabiliza preço plausível (M1) → reduzir fases ou repensar o formato, sem baixar a régua de revisão.
- Menos de 3 de 5 famílias com práticas em 2 ou mais semanas distintas no piloto (M2) → investigar barreiras antes de ampliar.
- Qualquer incidente de segurança infantil, exposição de dados ou cobrança indevida, em qualquer marco → interromper o fluxo afetado imediatamente.

## Decisões pendentes do responsável

- Aprovar (ou alterar) este corte: faixa 6–35 meses, gratuito, local-first, Android, uma criança.
- Autorizar o experimento de escolha com 5 adultos (protocolo, contato e coleta).
- Designar revisores independentes e a capacidade editorial disponível.
- Definir aparelhos do piloto, canal de distribuição fechada e responsável por suporte.
- Preço, canal de venda e modelo comercial: decisão posterior ao piloto, fora da v1.0.
