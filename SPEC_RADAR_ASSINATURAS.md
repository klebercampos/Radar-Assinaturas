# Especificação Completa e Prompt — Radar Assinaturas (Flutter PWA + Radar Premium)

## Parte 1: Prompt Pronto para Colar no Cursor AI

Abra o Cursor AI no seu repositório `Radar-Assinaturas`, anexe este arquivo `SPEC_RADAR_ASSINATURAS.md` e cole o prompt abaixo:

```text
Leia o arquivo SPEC_RADAR_ASSINATURAS.md na raiz do projeto e refatore o aplicativo Flutter Radar Assinaturas para implementar 100% do layout, identidade visual, telas, funcionalidades e sistema de monetização Radar Premium descritos nele.

Requisitos obrigatórios de execução:
1. Não quebre o deploy do GitHub Pages: mantenha compatibilidade total com Flutter Web (flutter build web --release --base-href /Radar-Assinaturas/), sem adicionar plugins nativos que falhem na compilação Web.
2. Design fiel e responsivo: aplique a paleta verde #1F9D63, os cards pastel de KPI no Dashboard, o gráfico de rosca por categoria (CustomPainter), as barras de status (Essencial, Opcional, Desperdício), o card escuro #1E2229 na tela Economia (garantindo com Expanded e FittedBox que os valores de Gasto Mensal, Gasto Anual e Por Dia nunca se sobreponham em telas estreitas como iPhone) e o AppDrawer completo com o card do plano no rodapé.
3. Funcionalidades completas e persistentes: implemente CRUD completo em shared_preferences para Assinaturas, Categorias customizadas, Status customizados e Perfil do usuário; adicione a tela Alertas com o botão Verificar; e implemente a tela Antes da Cobrança com paywall para usuários gratuitos e Detector de Desperdício + Gerador de Mensagem de Cancelamento para usuários Premium.
4. Monetização funcional: implemente o PlanService com limite de 5 assinaturas no Plano Gratuito, oferta Radar Premium (R$ 19/mês ou R$ 149/ano) e ativação instantânea via código (aceitando RADARPRO2026 para desbloqueio imediato) + opção de resetar para Gratuito em Ajustes para eu poder testar os dois fluxos no iPhone.
5. Ao finalizar os arquivos, rode flutter analyze e flutter build web --release --base-href /Radar-Assinaturas/ no terminal para garantir zero erros de compilação antes de eu fazer o commit/push para main.
```

---

## Parte 2: Especificação Técnica e Funcional do Aplicativo

### 1. Visão Geral & Objetivo
Evoluir o aplicativo Flutter **Radar Assinaturas** (hospedado via GitHub Pages em `/Radar-Assinaturas/`) unindo a arquitetura limpa e persistência local existente com a identidade visual, fluxos de tela, análise financeira e modelo de monetização **Radar Premium** inspirados no protótipo de referência.

- **Stack Técnica:** Flutter (Material 3), Dart, `shared_preferences` (persistência local JSON), `flutter_local_notifications` (lembretes/alertas locais).
- **Compatibilidade Obrigatória:** Flutter Web PWA responsivo para iPhone (Safari / Tela de Início) e desktop, mantendo `base-href` `/Radar-Assinaturas/` e deploy automatizado via GitHub Actions sem quebrar o build.
- **Idioma da Interface:** Português do Brasil (`pt-BR`), moeda em Real (`R$ 0.000,00`).

---

### 2. Identidade Visual & Sistema de Cores (Theme)
Manter estética limpa, moderna, com fundo claro, cartões arredondados (`borderRadius: 16`), bordas sutis (`#E5E7EB`) e acentos semânticos bem definidos:

- **Marca / Cabeçalho:** Ícone circular verde com símbolo de radar + título **Radar** + botão de menu lateral (`Drawer`) no topo esquerdo.
- **Paleta Principal:**
  - `primaryGreen`: `#1F9D63` (Botões principais, logo, item ativo do Drawer, barras de progresso Essencial, coroa Premium)
  - `scaffoldBackground`: `#F8FAFC` / `#FFFFFF`
  - `cardSurface`: `#FFFFFF` com borda `#E5E7EB`
  - `darkImpactCard`: `#1E2229` (Card escuro de alto contraste da tela Economia)
- **Cards Pastel de KPI (Dashboard):**
  - **Total Mensal:** Fundo `#ECFDF5` (verde-menta suave), ícone de cartão `#1F9D63`
  - **Projeção Anual:** Fundo `#EFF6FF` (azul suave), ícone de tendência `#3B82F6`
  - **Assinaturas Ativas:** Fundo `#F5F3FF` (lilás suave), ícone de camadas `#8B5CF6`
  - **Impacto Financeiro:** Fundo `#FEF2F2` (rosa suave), ícone de queda `#EF4444`, destaque numérico em vermelho `#DC2626`
- **Cores Semânticas de Status:**
  - **Essencial:** Verde `#16A34A` (badge fundo `#DCFCE7`)
  - **Opcional:** Âmbar `#F59E0B` (badge fundo `#FEF3C7`)
  - **Desperdício:** Vermelho `#EF4444` (badge fundo `#FEE2E2`)

---

### 3. Arquitetura de Pastas (`lib/`)
Manter e expandir a estrutura modular:
- `lib/main.dart`
- `lib/theme/app_theme.dart`
- `lib/models/subscription_model.dart` (Assinatura, Categoria, Status, Plano)
- `lib/services/storage_service.dart` (CRUD completo em `shared_preferences`)
- `lib/services/plan_service.dart` (Controle do plano Gratuito vs. Radar Premium, limite de 5 assinaturas e ativação por código/chave)
- `lib/services/notification_service.dart` (Agendamento e verificação de cobranças próximas)
- `lib/widgets/app_drawer.dart` (Menu lateral completo com card do plano no rodapé)
- `lib/widgets/category_donut_chart.dart` (Gráfico de rosca customizado com `CustomPainter` responsivo)
- `lib/widgets/premium_paywall_dialog.dart` (Tela/Modal de bloqueio e upgrade)
- `lib/screens/dashboard_screen.dart`
- `lib/screens/subscriptions_screen.dart`
- `lib/screens/before_billing_screen.dart` (Antes da Cobrança — Recurso Premium)
- `lib/screens/alerts_screen.dart`
- `lib/screens/economy_screen.dart`
- `lib/screens/settings_screen.dart`

---

### 4. Navegação & Funcionalidades Detalhadas

#### 4.1 Menu Lateral (`AppDrawer`)
Cabeçalho com ícone verde + **Radar** e botão fechar (`X`).
Itens de navegação:
1. **Dashboard** (ícone grid — destaque verde `#1F9D63` quando ativo)
2. **Assinaturas** (ícone cartão)
3. **Antes da Cobrança** (ícone funil/alerta — tag/cadeado Premium)
4. **Alertas** (ícone sino)
5. **Economia** (ícone cofrinho)
6. **Ajustes** (ícone engrenagem)

**Rodapé fixo do Drawer:**
Card mostrando status atual:
- Se Gratuito: **"Plano Gratuito — Até 5 assinaturas"** + botão verde **"Fazer Upgrade"**.
- Se Premium: **"Radar Premium Ativo"** com ícone de coroa.

#### 4.2 Tela 1: Dashboard (`dashboard_screen.dart`)
- **Saudação:** `"Olá, [Nome do Usuário] 👋"` + subtítulo `"Aqui está o resumo das suas assinaturas"`.
- **Cards KPI:**
  1. `TOTAL MENSAL` (soma das assinaturas ativas normalizadas por mês)
  2. `PROJEÇÃO ANUAL` (`Total Mensal * 12`)
  3. `ASSINATURAS ATIVAS` (contagem de ativas)
  4. `IMPACTO FINANCEIRO`: `"Você está gastando R$ X/mês. Isso representa R$ Y por ano."`
- **Gastos por Categoria:** Gráfico de rosca (`Donut Chart`) desenhado com `CustomPainter` + legenda inferior com bolinha colorida e valor mensal em `R$`.
- **Análise por Status:** Barras de progresso proporcionais para **Essencial** (verde), **Opcional** (âmbar) e **Desperdício** (vermelho), exibindo `(quantidade)` e `R$ valor/mês`.
- **Próximas Cobranças:** Lista ordenada pelos vencimentos mais próximos com nome do serviço, `"Dia XX"`, valor `R$ XX,XX` e contagem regressiva (`"Hoje"`, `"Amanhã"`, `"Em X dias"`).
- **Ações Rápidas:**
  1. **Nova Assinatura** (`Adicione manualmente`) -> abre formulário de cadastro (respeitando limite de 5 no plano gratuito).
  2. **Ver Alertas** (`Cobranças próximas`) -> navega para `AlertsScreen`.
  3. **Ver Economia** (`Quanto pode economizar`) -> navega para `EconomyScreen`.

#### 4.3 Tela 2: Assinaturas (`subscriptions_screen.dart`)
- Cabeçalho: **Assinaturas** + subtítulo `"X ativas · Y canceladas"` + botão verde `+` no topo direito.
- Cards de assinatura contendo ícone da categoria em quadrado pastel, nome do serviço, bolinha + categoria, badge de Status (`Essencial`, `Opcional` ou `Desperdício`), valor em negrito, `"Dia XX"` e menu `⋮` (**Editar**, **Alterar Status**, **Gerar Texto de Cancelamento**, **Marcar como Cancelada / Reativar** e **Excluir**).
- Modal/Tela de Cadastro e Edição com nome, valor (`R$`), ciclo (Mensal / Anual), dia da cobrança (1–31), categoria, status, antecedência de alerta (1, 3, 7 dias) e observações/link de cancelamento.

#### 4.4 Tela 3: Antes da Cobrança (`before_billing_screen.dart`) — Recurso Premium
- **Se `isPremium == false`:** Exibe tela de bloqueio limpa com ícone de cadeado em quadrado verde suave, título **"Recurso Premium"**, descrição *"Esta funcionalidade está disponível apenas no plano premium."* e botão verde **"Desbloquear agora"**.
- **Se `isPremium == true`:** Exibe radar de cobranças nos próximos 7 dias, detector inteligente de desperdício e gerador de mensagem de cancelamento pronta para copiar.

#### 4.5 Tela 4: Alertas (`alerts_screen.dart`)
- Cabeçalho: **Alertas** + subtítulo `"Tudo em dia"` (ou `"X cobranças próximas"`) + botão verde **"Verificar"**.
- Varre assinaturas ativas para os próximos 7 dias, exibe feedback visual e dispara/agenda notificação local via `NotificationService`.

#### 4.6 Tela 5: Economia (`economy_screen.dart`)
- Cabeçalho: **Economia** + subtítulo `"Descubra quanto você pode economizar"`.
- **Card Escuro (`#1E2229`) — Impacto Financeiro:**
  - 3 colunas com `Expanded` + `FittedBox(fit: BoxFit.scaleDown)` para evitar sobreposição em telas estreitas: **Gasto Mensal**, **Gasto Anual** e **Por Dia** (`Total Mensal / 30`).
  - Caixa interna com ícone de lâmpada mostrando o custo anual total.
- **Secção `Possíveis Desperdícios`:** Lista assinaturas marcadas como **Desperdício** (e **Opcionais**) com projeção de economia em 1 mês, 1 ano e 5 anos.

#### 4.7 Tela 6: Ajustes (`settings_screen.dart`)
- Cabeçalho: **Ajustes** + subtítulo `"Gerencie sua conta e personalizações"`.
- Card de perfil (Nome e E-mail editáveis).
- Seletor em pílula `[ Categorias ]` | `[ Status ]` com CRUD completo e botão verde `+ Nova` / `+ Novo`.
- Card **Seu Plano** (`Gratuito` / `Premium`) com destaque **Radar Premium** (**R$ 19 /mês** e opção **R$ 149 /ano**), botão **Fazer Upgrade**, ativação por código (`RADARPRO2026`) e opção de alternar/resetar plano para testes.
- Exportação/importação de backup em JSON.

---

### 5. Regras de Negócio & Monetização (`PlanService`)
1. **Limite Gratuito:** Máximo de **5 assinaturas ativas** cadastradas simultaneamente; ao tentar adicionar a 6.ª, abre o `PremiumPaywallDialog`.
2. **Bloqueio de Recursos Pro:** **Antes da Cobrança** e **Gerador de Cancelamento Automático** verificam `PlanService.isPremium`.
3. **Ativação Imediata no PWA:** Modal **Radar Premium** com planos **Mensal (R$ 19/mês)** e **Anual (R$ 149/ano)**, campo para chave de ativação (`RADARPRO2026` habilitado para validação) e persistência em `shared_preferences`.