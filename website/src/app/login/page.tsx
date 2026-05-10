'use client';

import { useState } from 'react';
import Link from 'next/link';
import { useRouter } from 'next/navigation';
import { useForm } from 'react-hook-form';
import { z } from 'zod';
import { zodResolver } from '@hookform/resolvers/zod';
import { Container } from '@/components/layout/Container';
import { Card } from '@/components/ui/Card';
import { Button } from '@/components/ui/Button';
import { Input } from '@/components/ui/Input';

const schema = z.object({
  identifier: z
    .string()
    .min(1, 'Email or phone is required')
    .refine(
      (v) => v.includes('@') || /^\+?[0-9]{10,15}$/.test(v),
      'Enter a valid email or phone',
    ),
  password: z.string().min(8, 'Password must be at least 8 characters'),
});

type FormValues = z.infer<typeof schema>;

export default function LoginPage() {
  const router = useRouter();
  const [serverError, setServerError] = useState<string | null>(null);

  const {
    register,
    handleSubmit,
    formState: { errors, isSubmitting },
  } = useForm<FormValues>({ resolver: zodResolver(schema) });

  const onSubmit = async (values: FormValues) => {
    setServerError(null);
    // MOCK — in Phase 7 this calls vs-authentication-gateway /auth/login
    await new Promise((r) => setTimeout(r, 600));
    if (values.password === 'fail') {
      setServerError('Invalid credentials');
      return;
    }
    router.push('/dashboard');
  };

  return (
    <Container width="narrow" className="py-12">
      <Card className="p-8">
        <h1 className="font-display text-2xl font-semibold">Welcome back</h1>
        <p className="mt-1 text-sm text-ink-muted">
          Sign in to your VastuSetu account.
        </p>

        <form onSubmit={handleSubmit(onSubmit)} className="mt-6 space-y-4">
          <Input
            label="Email or phone"
            placeholder="you@example.com or +91 98765 43210"
            autoComplete="username"
            error={errors.identifier?.message}
            {...register('identifier')}
          />
          <Input
            label="Password"
            type="password"
            autoComplete="current-password"
            error={errors.password?.message}
            {...register('password')}
          />

          {serverError && (
            <div className="rounded-lg border border-red-200 bg-red-50 px-3 py-2 text-sm text-red-700">
              {serverError}
            </div>
          )}

          <Button type="submit" loading={isSubmitting} fullWidth size="lg">
            Sign in
          </Button>

          <div className="flex items-center justify-between text-sm">
            <Link href="/forgot-password" className="text-brand-700 hover:underline">
              Forgot password?
            </Link>
            <Link href="/register" className="text-ink-soft hover:text-brand-500">
              Create an account
            </Link>
          </div>
        </form>
      </Card>
    </Container>
  );
}
