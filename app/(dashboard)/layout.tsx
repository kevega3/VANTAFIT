'use client';

import { ReactNode } from 'react';
import Link from 'next/link';
import { useSession, signOut } from 'next-auth/react';
import { useRouter } from 'next/navigation';
import { useEffect } from 'react';
import styles from './dashboard.module.css';

export default function DashboardLayout({ children }: { children: ReactNode }) {
  const { data: session, status } = useSession();
  const router = useRouter();

  useEffect(() => {
    if (status === 'unauthenticated') {
      router.push('/login');
    }
  }, [status, router]);

  if (status === 'loading') {
    return <div style={{ padding: '20px' }}>Loading...</div>;
  }

  if (!session) {
    return null;
  }

  return (
    <div className={styles.container}>
      <aside className={styles.sidebar}>
        <div className={styles.logo}>VantaFit</div>

        <nav className={styles.nav}>
          <Link href="/dashboard" className={styles.link}>
            Dashboard
          </Link>
          <Link href="/rutina" className={styles.link}>
            Entrenar
          </Link>
          <Link href="/historial" className={styles.link}>
            Historial
          </Link>
        </nav>

        <div className={styles.userSection}>
          <div className={styles.userName}>{session?.user?.email}</div>
          <button
            className={styles.logoutButton}
            onClick={() => signOut({ callbackUrl: '/login' })}
          >
            Logout
          </button>
        </div>
      </aside>

      <main className={styles.main}>{children}</main>
    </div>
  );
}
