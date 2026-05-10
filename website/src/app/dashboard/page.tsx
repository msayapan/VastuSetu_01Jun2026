import { StubPage } from '@/components/layout/StubPage';

export const metadata = { title: 'Your Dashboard' };

export default function Page() {
  return (
    <StubPage
      title="Your Dashboard"
      phase="Phase 4"
      description="Saved properties, alerts, subscription management, and KYC status."
    />
  );
}
