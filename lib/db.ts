import { Pool } from 'pg';

let pool: Pool;

function getPool(): Pool {
  if (!pool) {
    pool = new Pool({
      connectionString: process.env.DATABASE_URL,
      ssl: process.env.NODE_ENV === 'production' ? { rejectUnauthorized: false } : false,
    });

    pool.on('error', (err) => {
      console.error('Unexpected error on idle client', err);
    });
  }

  return pool;
}

export async function query<T = any>(
  text: string,
  params?: (string | number | null | undefined)[]
): Promise<T[]> {
  const client = await getPool().connect();
  try {
    const result = await client.query(text, params?.filter(p => p !== undefined) || []);
    return result.rows as T[];
  } finally {
    client.release();
  }
}

export async function queryOne<T = any>(
  text: string,
  params?: (string | number | null | undefined)[]
): Promise<T | null> {
  const results = await query<T>(text, params);
  return results.length > 0 ? results[0] : null;
}

export async function execute(
  text: string,
  params?: (string | number | null | undefined)[]
): Promise<void> {
  const client = await getPool().connect();
  try {
    await client.query(text, params?.filter(p => p !== undefined) || []);
  } finally {
    client.release();
  }
}

export async function closePool(): Promise<void> {
  if (pool) {
    await pool.end();
  }
}
