import { StubPage } from '@/components/layout/StubPage';

export const metadata = { title: 'Builder Profile' };

export default function Page({ params }: { params: { id: string } }) {
  return (
    <StubPage
      title="Builder profile"
      phase="Phase 4"
      description={`5-star ratings, projects, contact form for builder ${params.id}.`}
    />
  );
}
