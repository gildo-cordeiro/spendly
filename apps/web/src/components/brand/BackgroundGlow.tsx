/** Brilho de fundo com a paleta da marca; só decorativo. */
export function BackgroundGlow() {
  return (
    <div className="pointer-events-none fixed inset-0 -z-10 overflow-hidden" aria-hidden="true">
      <div className="absolute -top-40 -right-32 size-[520px] rounded-full bg-accent/25 blur-3xl dark:bg-primary/12" />
      <div className="absolute top-1/3 -left-40 size-[440px] rounded-full bg-primary/15 blur-3xl dark:bg-primary/8" />
      <div className="absolute -bottom-48 right-1/4 size-[380px] rounded-full bg-accent/15 blur-3xl dark:bg-primary/8" />
    </div>
  )
}
