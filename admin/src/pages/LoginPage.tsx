import { useState } from 'react';
import { Card, Form, Input, Button, Typography, message } from 'antd';
import { UserOutlined, LockOutlined } from '@ant-design/icons';
import { useNavigate } from 'react-router-dom';
import { useAuth } from '../hooks/useAuth';

const { Title } = Typography;

export default function LoginPage() {
  const [loading, setLoading] = useState(false);
  const { login } = useAuth();
  const navigate = useNavigate();

  const onFinish = async (values: { iin: string; password: string }) => {
    setLoading(true);
    try {
      await login(values.iin, values.password);
      navigate('/');
    } catch {
      message.error('Неверный ИИН или пароль');
    } finally {
      setLoading(false);
    }
  };

  return (
    <div style={{ minHeight: '100vh', display: 'flex', alignItems: 'center', justifyContent: 'center', background: '#f5f3f0' }}>
      <Card style={{ width: 400, boxShadow: '0 2px 8px rgba(0,0,0,0.1)' }}>
        <div style={{ textAlign: 'center', marginBottom: 24 }}>
          <Title level={3} style={{ color: '#6DBF25', marginBottom: 4 }}>NIS Alumni</Title>
          <Title level={5} style={{ color: '#895B3B', margin: 0, fontWeight: 400 }}>Админ-панель</Title>
        </div>
        <Form onFinish={onFinish} layout="vertical">
          <Form.Item name="iin" rules={[{ required: true, message: 'Введите ИИН' }]}>
            <Input prefix={<UserOutlined />} placeholder="ИИН" maxLength={12} size="large" />
          </Form.Item>
          <Form.Item name="password" rules={[{ required: true, message: 'Введите пароль' }]}>
            <Input.Password prefix={<LockOutlined />} placeholder="Пароль" size="large" />
          </Form.Item>
          <Form.Item>
            <Button type="primary" htmlType="submit" loading={loading} block size="large">
              Войти
            </Button>
          </Form.Item>
        </Form>
      </Card>
    </div>
  );
}
