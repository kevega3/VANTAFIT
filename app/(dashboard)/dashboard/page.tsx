'use client';

import Link from 'next/link';
import styles from './page.module.css';

export default function DashboardPage() {
  return (
    <div className={styles.container}>
      <h1 className={styles.title}>Dashboard</h1>
      <p className={styles.subtitle}>Choose your routine</p>

      <div className={styles.routinesGrid}>
        <Link href="/rutina/1" className={styles.routineCard}>
          <div className={styles.cardContent}>
            <h2>Push</h2>
            <p>Chest, Shoulders, Triceps</p>
          </div>
        </Link>

        <Link href="/rutina/2" className={styles.routineCard}>
          <div className={styles.cardContent}>
            <h2>Pull</h2>
            <p>Back, Biceps</p>
          </div>
        </Link>

        <Link href="/rutina/3" className={styles.routineCard}>
          <div className={styles.cardContent}>
            <h2>Legs</h2>
            <p>Quadriceps, Hamstrings, Calves</p>
          </div>
        </Link>
      </div>
    </div>
  );
}
