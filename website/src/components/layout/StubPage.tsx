import Link from 'next/link';
import { Construction } from 'lucide-react';
import { Container } from './Container';
import { Card } from '@/components/ui/Card';

/**
 * Placeholder shell for pages whose UI is scoped for a later phase.
 * The route exists and is type-safe; the implementation is deferred.
 */
export function StubPage({
  title,
  phase,
  description,
}: {
  title: string;
  phase: string;
  description?: string;
}) {
  return (
    <Container width="narrow" className="py-16">
      <Card className="p-12 text-center">
        <div className="mx-auto flex h-12 w-12 items-center justify-center rounded-full bg-brand-50 text-brand-500">
          <Construction className="h-6 w-6" />
        </div>
        <h1 className="mt-6 font-display text-2xl font-semibold">{title}</h1>
        {description && <p className="mt-2 text-ink-muted">{description}</p>}
        <p className="mt-4 text-sm text-ink-muted">
          This page is scaffolded but not yet implemented. Coming in {phase}.
        </p>
        <div className="mt-8">
          <Link
            href="/"
            className="inline-flex h-10 items-center rounded-lg border border-canvas-border bg-canvas-raised px-4 text-sm font-medium text-ink hover:bg-canvas-sunken"
          >
            Back to home
          </Link>
        </div>
      </Card>
    </Container>
  );
}
