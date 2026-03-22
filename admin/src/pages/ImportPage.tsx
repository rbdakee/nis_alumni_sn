import { useState } from 'react';
import { Upload, Button, message, Alert, List, Typography } from 'antd';
import { InboxOutlined, DownloadOutlined } from '@ant-design/icons';
import type { UploadFile } from 'antd';
import type { ImportResult } from '../types';
import { importCsv } from '../api/endpoints';

const { Dragger } = Upload;

export default function ImportPage() {
  const [file, setFile] = useState<UploadFile | null>(null);
  const [loading, setLoading] = useState(false);
  const [result, setResult] = useState<ImportResult | null>(null);

  const handleImport = async () => {
    if (!file?.originFileObj) { message.warning('Выберите файл'); return; }
    setLoading(true);
    try {
      const r = await importCsv(file.originFileObj);
      setResult(r.data);
      message.success('Импорт завершен');
    } catch {
      message.error('Ошибка импорта');
    } finally {
      setLoading(false);
    }
  };

  const downloadCredentials = () => {
    if (!result?.credentials) return;
    const blob = new Blob([result.credentials], { type: 'text/csv' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = 'credentials.csv';
    a.click();
    URL.revokeObjectURL(url);
  };

  return (
    <>
      <h2>Импорт CSV</h2>
      <Dragger
        maxCount={1}
        accept=".csv"
        beforeUpload={() => false}
        onChange={({ fileList }) => setFile(fileList[0] || null)}
        style={{ marginBottom: 16 }}
      >
        <p className="ant-upload-drag-icon"><InboxOutlined /></p>
        <p className="ant-upload-text">Нажмите или перетащите CSV файл</p>
        <p className="ant-upload-hint">Файл с данными выпускников для импорта</p>
      </Dragger>
      <Button type="primary" onClick={handleImport} loading={loading} disabled={!file} style={{ marginBottom: 24 }}>
        Импортировать
      </Button>

      {result && (
        <div>
          <Alert type="success" message={`Создано: ${result.created}, Пропущено: ${result.skipped}`} style={{ marginBottom: 16 }} />
          {result.errors.length > 0 && (
            <Alert type="warning" message="Ошибки" description={
              <List size="small" dataSource={result.errors} renderItem={(e) => <List.Item><Typography.Text type="danger">{e}</Typography.Text></List.Item>} />
            } style={{ marginBottom: 16 }} />
          )}
          {result.credentials && (
            <Button icon={<DownloadOutlined />} onClick={downloadCredentials}>
              Скачать credentials.csv
            </Button>
          )}
        </div>
      )}
    </>
  );
}
