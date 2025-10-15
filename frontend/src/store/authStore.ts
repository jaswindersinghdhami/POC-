import { create } from 'zustand';
import { persist } from 'zustand/middleware';
import { authService, type AuthResponse, type LoginPayload, type RegisterPayload } from '../services/authService';
import type { User } from '../types/user';

export type AuthStatus = 'idle' | 'loading';

interface AuthSlice {
  user: User | null;
  token: string | null;
  status: AuthStatus;
  error: string | null;
  login: (payload: LoginPayload) => Promise<void>;
  register: (payload: RegisterPayload) => Promise<void>;
  logout: () => void;
  setSession: (session: AuthResponse) => void;
}

const useAuthStore = create<AuthSlice>()(
  persist(
    (set, get) => ({
      user: null,
      token: null,
      status: 'idle',
      error: null,
      async login(payload) {
        set({ status: 'loading', error: null });
        try {
          const session = await authService.login(payload);
          set({
            user: session.user,
            token: session.token,
            status: 'idle'
          });
        } catch (error) {
          const message = error instanceof Error ? error.message : 'Unable to sign in';
          set({ status: 'idle', error: message });
          throw error;
        }
      },
      async register(payload) {
        set({ status: 'loading', error: null });
        try {
          const session = await authService.register(payload);
          set({
            user: session.user,
            token: session.token,
            status: 'idle'
          });
        } catch (error) {
          const message = error instanceof Error ? error.message : 'Unable to create account';
          set({ status: 'idle', error: message });
          throw error;
        }
      },
      logout() {
        set({ user: null, token: null, error: null });
      },
      setSession(session) {
        set({ user: session.user, token: session.token, status: 'idle', error: null });
      }
    }),
    {
      name: 'chat-auth',
      partialize: (state) => ({ user: state.user, token: state.token })
    }
  )
);

export default useAuthStore;
