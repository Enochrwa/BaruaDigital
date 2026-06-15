import axios, { type InternalAxiosRequestConfig } from "axios";

import { useAuthStore } from "@/store/authStore";

/**
 * Base Axios instance for all BaruaDigital API calls.
 *
 * The base URL comes from `VITE_API_BASE_URL` (see `.env.example`), and the
 * access token is attached automatically from the auth store when present.
 */
export const apiClient = axios.create({
  baseURL: import.meta.env.VITE_API_BASE_URL ?? "http://localhost:8000/api/v1",
  headers: {
    "Content-Type": "application/json",
  },
});

apiClient.interceptors.request.use((config: InternalAxiosRequestConfig) => {
  const token = useAuthStore.getState().accessToken;

  if (token) {
    config.headers.set("Authorization", `Bearer ${token}`);
  }

  return config;
});
