'use client';

import { useCallback } from 'react';
import { useRouter } from 'next/navigation';
import { useMutation } from '@tanstack/react-query';

import { authApi } from '@/lib/api/auth';
import { useAuthStore } from '@/lib/auth/store';
import type { LoginRequest } from '@/types/user';

export function useAuth() {
  const router = useRouter();
  const setSession = useAuthStore((s) => s.setSession);
  const setUser = useAuthStore((s) => s.setUser);
  const clear = useAuthStore((s) => s.clear);
  const user = useAuthStore((s) => s.user);
  const accessToken = useAuthStore((s) => s.accessToken);
  const isAuthed = useAuthStore((s) => s.isAuthenticated)();

  const loginMutation = useMutation({
    mutationFn: (payload: LoginRequest) => authApi.login(payload),
    onSuccess: (data) => {
      setSession({
        accessToken: data.accessToken,
        userId: data.userId,
        expiresIn: data.expiresIn,
      });
    },
  });

  const logout = useCallback(async () => {
    try {
      if (accessToken) await authApi.logout();
    } catch {
      // Best-effort: even if the server call fails we still clear locally.
    }
    clear();
    router.push('/login');
  }, [accessToken, clear, router]);

  return {
    user,
    isAuthenticated: isAuthed,
    accessToken,
    login: loginMutation.mutateAsync,
    isLoggingIn: loginMutation.isPending,
    loginError: loginMutation.error,
    setUser,
    logout,
  };
}
