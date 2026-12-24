# Miudoo — estado e roadmap

**Status único do projeto.** Atualizado em 23/12/2026. Este é o único documento que afirma estado, status de tela ou andamento; os demais descrevem produto, escopo, requisitos, design e arquitetura. Escopo proposto da v1.0 em [scope-v1.md](scope-v1.md), ainda aguardando aprovação final do responsável.

## Estado verificado em 23/12/2026

O Miudoo é um **ensaio interno**, não um produto em lançamento. Uso com famílias, dados reais e distribuição **não estão autorizados**.

- **Código:** aplicativo Flutter Android (versão `0.2.0+2`) com onboarding, Hoje, Explorar, Jornada, Atividade, Jardim, Diário/Histórico, Perfil, lembretes locais e privacidade; mais um servidor de teste Windows em loopback com conta familiar, sincronização, ajuda e assinatura **simulados**, só para dados sintéticos.
- **O app completo só roda em debug.** Em release, o caminho atual é o legado com 8 fixtures. Unificar num único app de produção é trabalho da v1.0, ainda não feito.
- **Conteúdo revisado: zero.** Catálogo embutido com 8 atividades sintéticas e catálogo interno de debug com 32 rascunhos; nenhum item tem autor, revisão, fontes ou direitos registrados. Nada disso pode ir para famílias.
- **Release:** sem CI até a fase 1, sem assinatura de produção, sem canal de distribuição. A fase 1 autorizada em 23/12/2026 cobre tag de segurança, limpeza da documentação e CI mínima, sem mudar comportamento do app.
- **Validação:** nenhuma família usou o produto. A evidência é o relato do fundador; o teste de escolha com adultos (AV-01) não foi executado e segue inconclusivo. TalkBack e áudio em inglês ainda não foram ouvidos em aparelho real. Revisores independentes não foram designados e o custo de produzir uma jornada revisada nunca foi medido.
- **Visual:** direção aprovada pelo responsável em 19/12/2026 — jardim reservado à tela Jardim e aos resumos de progresso, cenas da primeira infância nas atividades e rotinas, celebração breve só após prática confirmada. As telas do ensaio existem e foram iteradas, mas **não há aprovação visual tela a tela registrada** nem revisão de acessibilidade concluída; tratar qualquer tela como “pronta” exige render atual conferido contra [design.md](design.md). Conta, família, assinatura e ajuda remota têm código de ensaio, mas estão fora da v1.0 proposta e não contam como entrega de produto.

## Agora

**Fase 1 — organização** (autorizada em 23/12/2026): tag de segurança, documentação enxuta com fonte única de estado e CI mínima provando format, análise, testes e build em máquina limpa. Sem mudança de comportamento do app e sem decisão de escopo embutida.

Em seguida, dependente do responsável: aprovar o corte da v1.0 em [scope-v1.md](scope-v1.md) e autorizar o experimento M0.

## Marcos até a v1.0

1. **M0 — Decisão e teste de escolha.** Aprovar o corte da v1.0 e rodar o experimento com 5 adultos do público prioritário (sugestão guiada × catálogo, cenários fictícios, sem crianças). *Saída:* se o catálogo igualar ou superar a sugestão, redesenhar o destaque da recomendação antes de investir em personalização.
2. **M1 — Uma jornada completa revisada.** Designar revisores independentes, produzir uma jornada ponta a ponta e medir custo e tempo por atividade. *Saída:* custo conhecido e compatível com preço plausível; se não for, reduzir fases ou repensar o formato — não baixar a régua de revisão. Em paralelo: um único app de produção, catálogo sem expiração vazia, identidade e assinatura de release.
3. **M2 — Piloto fechado gratuito (5 famílias, 4 semanas).** Conteúdo das fases do piloto revisado, gates de [scope-v1.md](scope-v1.md) cumpridos, suporte e suspensão operando, medição consentida. *Saída:* pelo menos 3 de 5 famílias com práticas em 2 ou mais semanas distintas; ativação e tempo até escolher registrados; zero incidentes de segurança ou privacidade.
4. **M3 — Endurecimento e beta ampliado (20–30 famílias).** Privacidade, termos e marca fechados; distribuição assinada com autoridade de release e recuperação; acessibilidade verificada; exportação, importação e migração provadas. *Saída:* retenção nas semanas 2 e 4 estável ou crescente, onboarding concluído sem ajuda pela maioria, suporte dentro do tempo de resposta interno.
5. **M4 — v1.0 estável e decisão comercial separada.** Android, gratuito, local-first. Assinatura só depois, com catálogo pago profundo, cadência comprovada, preço testado com famílias reais e canal validado. Cinco famílias não concluem viabilidade comercial.

**Parada ou revisão em qualquer marco:** catálogo vence a sugestão no M0; custo de revisão inviabiliza preço no M1; menos de 3 de 5 famílias retornam no M2; qualquer incidente de segurança infantil, exposição de dados ou cobrança indevida interrompe o fluxo afetado.

## Depois da v1.0

Somente com evidência do piloto: conta familiar e sincronização, assinatura, iOS, outras faixas etárias e disciplinas. Cada um exige decisão própria do responsável e, quando envolver dados reais ou cobrança, desenho de produção — o servidor de teste atual não é promovido a backend.

## Como manter este documento

Atualizar a data e o estado verificado a cada marco ou decisão relevante, com evidência (commit, render, resultado de teste ou registro de piloto). Status sem data e sem evidência não entra. Histórico fica no Git, não aqui.
