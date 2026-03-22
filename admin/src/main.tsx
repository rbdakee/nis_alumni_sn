import { StrictMode } from 'react';
import { createRoot } from 'react-dom/client';
import { BrowserRouter } from 'react-router-dom';
import { ConfigProvider } from 'antd';
import ruRU from 'antd/locale/ru_RU';
import { AuthProvider } from './hooks/AuthProvider';
import App from './App';
import './index.css';

const basename = window.location.pathname.startsWith('/admin') ? '/admin' : '/';

createRoot(document.getElementById('root')!).render(
  <StrictMode>
    <BrowserRouter basename={basename}>
      <ConfigProvider
        locale={ruRU}
        theme={{ token: { colorPrimary: '#6DBF25', borderRadius: 8 } }}
      >
        <AuthProvider>
          <App />
        </AuthProvider>
      </ConfigProvider>
    </BrowserRouter>
  </StrictMode>,
);
