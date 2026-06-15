import { Outlet } from "react-router-dom";

/**
 * Root layout for the public-facing application.
 *
 * Houses the top navigation and footer shared across all routes. Sidebar
 * navigation, the dynamic form renderer, and document preview panes are
 * added in later phases per the development roadmap.
 */
export function AppLayout(): JSX.Element {
  return (
    <div className="flex min-h-screen flex-col">
      <header className="border-b">
        <div className="container flex h-16 items-center justify-between">
          <span className="text-lg font-semibold text-primary">BaruaDigital</span>
          <nav className="text-sm text-muted-foreground">
            <span>Templates</span>
          </nav>
        </div>
      </header>

      <main className="container flex-1 py-8">
        <Outlet />
      </main>

      <footer className="border-t py-6 text-center text-sm text-muted-foreground">
        BaruaDigital — generate professional documents, free of charge.
      </footer>
    </div>
  );
}
