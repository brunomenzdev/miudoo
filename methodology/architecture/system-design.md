# System design

List people and external systems first. Identify what is inside the product boundary, which party owns each fact and where credentials or data cross trust levels. Trace one successful request and one failure through those boundaries.

Group code that changes for the same business reason. Define a public operation and keep invariants near the state they protect. Use a shared domain vocabulary where rules are ambiguous. Introduce separate domain models only when meanings genuinely diverge. Check dependency direction and cycles before extracting services.

Use a C4 context view for unclear ownership, a container view for deployment questions and a Mermaid sequence for order-sensitive interactions. Label arrows with intent and data. Omit views that cannot change a decision. Record scaling or ownership triggers for splitting modules.
