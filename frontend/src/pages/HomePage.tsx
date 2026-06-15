/**
 * Landing page: introduces BaruaDigital and (in later phases) hosts the
 * "describe what you need" smart template matching search box.
 */
export function HomePage(): JSX.Element {
  return (
    <section className="flex flex-col items-center gap-4 py-12 text-center">
      <h1 className="text-3xl font-bold tracking-tight sm:text-4xl">
        Generate professional documents in minutes
      </h1>
      <p className="max-w-2xl text-muted-foreground">
        BaruaDigital helps you create job applications, rental agreements, contracts, and more —
        using guided forms, available in English, Kinyarwanda, and French.
      </p>
    </section>
  );
}
