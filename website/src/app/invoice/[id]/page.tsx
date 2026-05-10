import { StubPage } from '@/components/layout/StubPage';

export const metadata = { title: 'Invoice' };

export default function Page({ params }: { params: { id: string } }) {
  return (
    <StubPage
      title={`Invoice #${params.id.slice(0, 8)}`}
      phase="Phase 4"
      description="Download invoice PDF and view transaction details."
    />
  );
}
