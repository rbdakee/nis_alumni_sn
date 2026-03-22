import { useState, useCallback, type ReactNode } from 'react';
import { AuthContext } from './useAuth';
import { login as apiLogin } from '../api/endpoints';

export function AuthProvider({ children }: { children: ReactNode }) {
  const [token, setToken] = useState<string | null>(() => localStorage.getItem('admin_token'));

  const login = useCallback(async (iin: string, password: string) => {
    const res = await apiLogin(iin, password);
    const t = res.data.access_token;
    localStorage.setItem('admin_token', t);
    setToken(t);
  }, []);

  const logout = useCallback(() => {
    localStorage.removeItem('admin_token');
    setToken(null);
  }, []);

  return (
    <AuthContext.Provider value={{ token, isAuthenticated: !!token, login, logout }}>
      {children}
    </AuthContext.Provider>
  );
}
