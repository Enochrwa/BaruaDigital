import { createBrowserRouter } from "react-router-dom";

import { AppLayout } from "@/layouts/AppLayout";
import { HomePage } from "@/pages/HomePage";
import { NotFoundPage } from "@/pages/NotFoundPage";

/**
 * Top-level route configuration.
 *
 * Additional routes (template catalogue, dynamic form, document editor,
 * history, auth, admin) are added module-by-module per the development
 * roadmap, each as a child of `AppLayout` or a dedicated layout (e.g.,
 * `AdminLayout`, `AuthLayout`).
 */
export const router = createBrowserRouter([
  {
    path: "/",
    element: <AppLayout />,
    children: [
      { index: true, element: <HomePage /> },
      { path: "*", element: <NotFoundPage /> },
    ],
  },
]);
