import { Link } from "react-router-dom";

/** Fallback page rendered for unmatched routes. */
export function NotFoundPage(): JSX.Element {
  return (
    <section className="flex flex-col items-center gap-4 py-24 text-center">
      <h1 className="text-4xl font-bold">404</h1>
      <p className="text-muted-foreground">This page does not exist.</p>
      <Link to="/" className="text-primary underline">
        Back to home
      </Link>
    </section>
  );
}
