import { QueryClient } from "@tanstack/react-query";

/**
 * Shared TanStack Query client.
 *
 * Defaults are tuned for a forms-and-documents app: data such as the
 * template catalogue rarely changes, so a modest stale time avoids
 * refetch storms while keeping the UI responsive.
 */
export const queryClient = new QueryClient({
  defaultOptions: {
    queries: {
      staleTime: 60 * 1000, // 1 minute
      retry: 1,
      refetchOnWindowFocus: false,
    },
  },
});
