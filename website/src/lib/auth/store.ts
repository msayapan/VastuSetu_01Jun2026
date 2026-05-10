'use client';

import { create } from 'zustand';
import { persist, createJSONStorage } from 'zustand/middleware';
import type { User } from '@/types/user';

export interface AuthState {
  accessToken: string | null;
  userId: string | null;
  expiresAt: number | null;
  user: User | null;
  setSession: (input: {
    accessToken: string;
    userId: string;
    expiresIn: number;
  }) => void;
  setUser: (user: User | null) => void;
  clear: () => void;
  isAuthenticated: () => boolean;
}

/**
 * Zustand store persisted to localStorage under the `vs.auth` key.
 * Only the access token + user id are stored here; refresh tokens move to
 * httpOnly cookies in Phase 7.
 */
export const useAuthStore = create<AuthState>()(
  persist(
    (set, get) => ({
      accessToken: null,
      userId: null,
      expiresAt: null,
      user: null,
      setSession: ({ accessToken, userId, expiresIn }) => {
        set({
          accessToken,
          userId,
          expiresAt: Date.now() + expiresIn * 1000,
        });
      },
      setUser: (user) => set({ user }),
      clear: () =>
        set({ accessToken: null, userId: null, expiresAt: null, user: null }),
      isAuthenticated: () => {
        const { accessToken, expiresAt } = get();
        if (!accessToken) return false;
        if (expiresAt && expiresAt < Date.now()) return false;
        return true;
      },
    }),
    {
      name: 'vs.auth',
      storage: createJSONStorage(() => localStorage),
      partialize: (state) => ({
        accessToken: state.accessToken,
        userId: state.userId,
        expiresAt: state.expiresAt,
        user: state.user,
      }),
    },
  ),
);
