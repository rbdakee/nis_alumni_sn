import { useEffect, useState, useCallback } from 'react';
import { Table, Input, Button, Modal, Form, Select, Tag, Popconfirm, message, Space, InputNumber } from 'antd';
import { EditOutlined, StopOutlined } from '@ant-design/icons';
import type { User } from '../types';
import { getUsers, updateUser, deleteUser } from '../api/endpoints';

export default function UsersPage() {
  const [data, setData] = useState<User[]>([]);
  const [total, setTotal] = useState(0);
  const [loading, setLoading] = useState(false);
  const [page, setPage] = useState(1);
  const [search, setSearch] = useState('');
  const [yearFilter, setYearFilter] = useState<number | undefined>();
  const [editUser, setEditUser] = useState<User | null>(null);
  const [form] = Form.useForm();
  const limit = 20;

  const load = useCallback(() => {
    setLoading(true);
    getUsers({ skip: (page - 1) * limit, limit, q: search || undefined, graduation_year: yearFilter })
      .then((r) => { setData(r.data.items); setTotal(r.data.total); })
      .finally(() => setLoading(false));
  }, [page, search, yearFilter]);

  useEffect(() => { load(); }, [load]);

  const handleEdit = (user: User) => {
    setEditUser(user);
    form.setFieldsValue(user);
  };

  const handleSave = async () => {
    const values = await form.validateFields();
    await updateUser(editUser!.id, values);
    message.success('Обновлено');
    setEditUser(null);
    load();
  };

  const handleDeactivate = async (id: number) => {
    await deleteUser(id);
    message.success('Деактивирован');
    load();
  };

  const columns = [
    { title: 'ID', dataIndex: 'id', width: 60 },
    { title: 'ИИН', dataIndex: 'iin', width: 140 },
    { title: 'ФИО', render: (_: unknown, r: User) => `${r.last_name} ${r.first_name} ${r.middle_name || ''}`.trim() },
    { title: 'Год выпуска', dataIndex: 'graduation_year', width: 120 },
    { title: 'Город', dataIndex: 'current_city', width: 120 },
    { title: 'Роль', dataIndex: 'role', width: 100, render: (v: string) => <Tag color={v === 'admin' ? 'red' : 'green'}>{v}</Tag> },
    { title: 'Активен', dataIndex: 'is_active', width: 90, render: (v: boolean) => v ? <Tag color="green">Да</Tag> : <Tag color="default">Нет</Tag> },
    {
      title: 'Действия', width: 120,
      render: (_: unknown, r: User) => (
        <Space>
          <Button size="small" icon={<EditOutlined />} onClick={() => handleEdit(r)} />
          <Popconfirm title="Деактивировать?" onConfirm={() => handleDeactivate(r.id)}>
            <Button size="small" danger icon={<StopOutlined />} />
          </Popconfirm>
        </Space>
      ),
    },
  ];

  return (
    <>
      <h2>Пользователи</h2>
      <Space style={{ marginBottom: 16 }}>
        <Input.Search placeholder="Поиск по ФИО / ИИН" allowClear onSearch={(v) => { setSearch(v); setPage(1); }} style={{ width: 300 }} />
        <InputNumber placeholder="Год выпуска" onChange={(v) => { setYearFilter(v ?? undefined); setPage(1); }} style={{ width: 140 }} />
      </Space>
      <Table
        rowKey="id"
        columns={columns}
        dataSource={data}
        loading={loading}
        pagination={{ current: page, total, pageSize: limit, onChange: setPage, showSizeChanger: false }}
      />
      <Modal title="Редактировать пользователя" open={!!editUser} onOk={handleSave} onCancel={() => setEditUser(null)} okText="Сохранить" cancelText="Отмена">
        <Form form={form} layout="vertical">
          <Form.Item name="first_name" label="Имя"><Input /></Form.Item>
          <Form.Item name="last_name" label="Фамилия"><Input /></Form.Item>
          <Form.Item name="middle_name" label="Отчество"><Input /></Form.Item>
          <Form.Item name="graduation_year" label="Год выпуска"><InputNumber style={{ width: '100%' }} /></Form.Item>
          <Form.Item name="current_city" label="Город"><Input /></Form.Item>
          <Form.Item name="current_country" label="Страна"><Input /></Form.Item>
          <Form.Item name="email" label="Email"><Input /></Form.Item>
          <Form.Item name="phone" label="Телефон"><Input /></Form.Item>
          <Form.Item name="role" label="Роль">
            <Select options={[{ value: 'alumni', label: 'Alumni' }, { value: 'admin', label: 'Admin' }]} />
          </Form.Item>
          <Form.Item name="is_active" label="Активен">
            <Select options={[{ value: true, label: 'Да' }, { value: false, label: 'Нет' }]} />
          </Form.Item>
        </Form>
      </Modal>
    </>
  );
}
