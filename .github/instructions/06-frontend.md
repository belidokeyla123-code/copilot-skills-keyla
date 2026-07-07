## Frontend Development

### Componentes
- Componentes pequenos e reutilizáveis
- Props explícitas com tipos
- Estado mínimo necessário (derivar o resto)
- Performance: memo, useMemo, useCallback com critério
- Acessibilidade: roles, aria-labels, keyboard nav

### Estilo
- CSS Modules, Tailwind ou CSS-in-JS (consistente)
- Design System / tokens de design
- Responsivo (mobile-first)
- Temas light/dark

### Data Flow
- Estado global só quando necessário (Context/Zustand/Redux)
- Server state: React Query / SWR
- Cache e optimistic updates
- Loading/error/empty states em toda requisição
