import { create } from "zustand";

export interface AuthUser {
  id: string;
  email: string;
  fullName: string;
  role: "user" | "admin";
}

interface AuthState {
  user: AuthUser | null;
  accessToken: string | null;
  refreshToken: string | null;
  setSession: (session: { user: AuthUser; accessToken: string; refreshToken: string }) => void;
  setAccessToken: (accessToken: string) => void;
  clearSession: () => void;
}

/**
 * Holds the current authenticated user and JWT tokens in memory.
 *
 * Persistence (e.g., to localStorage) is intentionally left out of this
 * minimal scaffold; it will be added alongside the auth endpoints in
 * Phase 2 of the development roadmap, together with refresh-token rotation
 * handling.
 */
export const useAuthStore = create<AuthState>((set) => ({
  user: null,
  accessToken: null,
  refreshToken: null,
  setSession: ({ user, accessToken, refreshToken }) => set({ user, accessToken, refreshToken }),
  setAccessToken: (accessToken) => set({ accessToken }),
  clearSession: () => set({ user: null, accessToken: null, refreshToken: null }),
}));
