import Link from 'next/link';

export default function RutinaPage({
  params,
}: {
  params: Promise<{ id: string }>;
}) {
  return (
    <div>
      <h1>Routine Workouts</h1>
      <p>Coming soon...</p>
      <Link href="/dashboard">Back to Dashboard</Link>
    </div>
  );
}
