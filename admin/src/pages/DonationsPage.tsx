import { useEffect, useState, useCallback } from 'react';
import { Tabs, Table, Tag, Button, Space, Modal, Form, Input, InputNumber, Popconfirm, message } from 'antd';
import { CheckOutlined, CloseOutlined, PlusOutlined } from '@ant-design/icons';
import type { DonationCampaign, Donation } from '../types';
import { getCampaigns, updateCampaign, addCampaignReport, getDonations, updateDonation } from '../api/endpoints';

const statusColors: Record<string, string> = {
  pending: 'orange', active: 'green', completed: 'blue', rejected: 'red', confirmed: 'green',
};

function CampaignsTab() {
  const [data, setData] = useState<DonationCampaign[]>([]);
  const [total, setTotal] = useState(0);
  const [loading, setLoading] = useState(false);
  const [page, setPage] = useState(1);
  const [reportModal, setReportModal] = useState<number | null>(null);
  const [form] = Form.useForm();
  const limit = 20;

  const load = useCallback(() => {
    setLoading(true);
    getCampaigns({ skip: (page - 1) * limit, limit })
      .then((r) => { setData(r.data.items); setTotal(r.data.total); })
      .finally(() => setLoading(false));
  }, [page]);

  useEffect(() => { load(); }, [load]);

  const handleStatus = async (id: number, status: string) => {
    await updateCampaign(id, { status });
    message.success('Статус обновлен');
    load();
  };

  const handleReport = async () => {
    const values = await form.validateFields();
    await addCampaignReport(reportModal!, values);
    message.success('Отчет добавлен');
    setReportModal(null);
    form.resetFields();
  };

  const columns = [
    { title: 'ID', dataIndex: 'id', width: 60 },
    { title: 'Название', dataIndex: 'title' },
    { title: 'Тип', dataIndex: 'type', width: 100, render: (v: string) => <Tag>{v}</Tag> },
    { title: 'Статус', dataIndex: 'status', width: 110, render: (v: string) => <Tag color={statusColors[v]}>{v}</Tag> },
    { title: 'Цель', dataIndex: 'goal_amount', width: 120, render: (v: number) => `${v.toLocaleString()} тг` },
    { title: 'Собрано', dataIndex: 'collected_amount', width: 120, render: (v: number) => `${v.toLocaleString()} тг` },
    { title: 'Автор', render: (_: unknown, r: DonationCampaign) => r.author ? `${r.author.last_name} ${r.author.first_name}` : '-' },
    {
      title: 'Действия', width: 200,
      render: (_: unknown, r: DonationCampaign) => (
        <Space>
          {r.status === 'pending' && (
            <>
              <Popconfirm title="Одобрить?" onConfirm={() => handleStatus(r.id, 'active')}><Button size="small" icon={<CheckOutlined />} /></Popconfirm>
              <Popconfirm title="Отклонить?" onConfirm={() => handleStatus(r.id, 'rejected')}><Button size="small" danger icon={<CloseOutlined />} /></Popconfirm>
            </>
          )}
          <Button size="small" icon={<PlusOutlined />} onClick={() => setReportModal(r.id)}>Отчет</Button>
        </Space>
      ),
    },
  ];

  return (
    <>
      <Table rowKey="id" columns={columns} dataSource={data} loading={loading}
        pagination={{ current: page, total, pageSize: limit, onChange: setPage, showSizeChanger: false }} />
      <Modal title="Добавить отчет расходов" open={!!reportModal} onOk={handleReport} onCancel={() => setReportModal(null)} okText="Добавить" cancelText="Отмена">
        <Form form={form} layout="vertical">
          <Form.Item name="title" label="Название расхода" rules={[{ required: true }]}><Input /></Form.Item>
          <Form.Item name="amount" label="Сумма (тг)" rules={[{ required: true }]}><InputNumber style={{ width: '100%' }} min={0} /></Form.Item>
          <Form.Item name="description" label="Описание"><Input.TextArea rows={3} /></Form.Item>
          <Form.Item name="receipt_url" label="Ссылка на квитанцию"><Input /></Form.Item>
        </Form>
      </Modal>
    </>
  );
}

function DonationsTab() {
  const [data, setData] = useState<Donation[]>([]);
  const [total, setTotal] = useState(0);
  const [loading, setLoading] = useState(false);
  const [page, setPage] = useState(1);
  const limit = 20;

  const load = useCallback(() => {
    setLoading(true);
    getDonations({ skip: (page - 1) * limit, limit })
      .then((r) => { setData(r.data.items); setTotal(r.data.total); })
      .finally(() => setLoading(false));
  }, [page]);

  useEffect(() => { load(); }, [load]);

  const handleStatus = async (id: number, status: string) => {
    await updateDonation(id, { status });
    message.success('Статус обновлен');
    load();
  };

  const columns = [
    { title: 'ID', dataIndex: 'id', width: 60 },
    { title: 'Донор', render: (_: unknown, r: Donation) => r.user ? `${r.user.last_name} ${r.user.first_name}` : `#${r.user_id}` },
    { title: 'Кампания', render: (_: unknown, r: Donation) => r.campaign?.title || `#${r.campaign_id}` },
    { title: 'Сумма', dataIndex: 'amount', width: 120, render: (v: number) => `${v.toLocaleString()} тг` },
    { title: 'Статус', dataIndex: 'status', width: 110, render: (v: string) => <Tag color={statusColors[v]}>{v}</Tag> },
    { title: 'Квитанция', dataIndex: 'receipt_url', width: 100, render: (v?: string) => v ? <a href={v} target="_blank" rel="noreferrer">Открыть</a> : '-' },
    {
      title: 'Действия', width: 150,
      render: (_: unknown, r: Donation) => r.status === 'pending' ? (
        <Space>
          <Popconfirm title="Подтвердить?" onConfirm={() => handleStatus(r.id, 'confirmed')}><Button size="small" icon={<CheckOutlined />} /></Popconfirm>
          <Popconfirm title="Отклонить?" onConfirm={() => handleStatus(r.id, 'rejected')}><Button size="small" danger icon={<CloseOutlined />} /></Popconfirm>
        </Space>
      ) : null,
    },
  ];

  return (
    <Table rowKey="id" columns={columns} dataSource={data} loading={loading}
      pagination={{ current: page, total, pageSize: limit, onChange: setPage, showSizeChanger: false }} />
  );
}

export default function DonationsPage() {
  return (
    <>
      <h2>Донаты</h2>
      <Tabs items={[
        { key: 'campaigns', label: 'Кампании', children: <CampaignsTab /> },
        { key: 'donations', label: 'Донаты', children: <DonationsTab /> },
      ]} />
    </>
  );
}
