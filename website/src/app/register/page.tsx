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
  fullName: z.string().min(2, 'Enter your full name'),
  email: z.string().email('Enter a valid email'),
  phone: z
    .string()
    .regex(/^\+?[0-9]{10,15}$/, 'Phone must be 10–15 digits, optional + prefix'),
  password: z
    .string()
    .min(8, 'At least 8 characters')
    .regex(/[A-Z]/, 'Include at least one uppercase letter')
    .regex(/[0-9]/, 'Include at least one digit'),
  userType: z.enum(['BUYER', 'SELLER', 'AGENT']),
  acceptTerms: z.literal(true, { errorMap: () => ({ message: 'You must accept the terms' }) }),
});

type FormValues = z.infer<typeof schema>;

export default function RegisterPage() {
  const router = useRouter();
  const [serverError, setServerError] = useState<string | null>(null);

  const {
    register,
    handleSubmit,
    formState: { errors, isSubmitting },
  } = useForm<FormValues>({
    resolver: zodResolver(schema),
    defaultValues: { userType: 'BUYER' },
  });

  const onSubmit = async (values: FormValues) => {
    setServerError(null);
    // MOCK — in Phase 7 this calls vs-user-gateway POST /users/register
    await new Promise((r) => setTimeout(r, 800));
    router.push('/login');
  };

  return (
    <Container width="narrow" className="py-12">
      <Card className="p-8">
        <h1 className="font-display text-2xl font-semibold">Create your account</h1>
        <p className="mt-1 text-sm text-ink-muted">
          Get verified listings, builder ratings, and fraud protection — all free for buyers.
        </p>

        <form onSubmit={handleSubmit(onSubmit)} className="mt-6 space-y-4">
          <Input
            label="Full name"
            placeholder="As on your ID"
            error={errors.fullName?.message}
            {...register('fullName')}
          />
          <div className="grid gap-4 sm:grid-cols-2">
            <Input
              label="Email"
              type="email"
              autoComplete="email"
              error={errors.email?.message}
              {...register('email')}
            />
            <Input
              label="Phone"
              placeholder="+91 98765 43210"
              autoComplete="tel"
              error={errors.phone?.message}
              {...register('phone')}
            />
          </div>
          <Input
            label="Password"
            type="password"
            autoComplete="new-password"
            error={errors.password?.message}
            {...register('password')}
          />

          <div>
            <label className="mb-1 block text-sm font-medium text-ink">I am a...</label>
            <select
              {...register('userType')}
              className="h-11 w-full rounded-xl border border-canvas-border bg-canvas-raised px-3 text-sm focus:border-brand-300 focus:outline-none"
            >
              <option value="BUYER">Buyer</option>
              <option value="SELLER">Seller</option>
              <option value="AGENT">Agent</option>
            </select>
          </div>

          <label className="flex items-start gap-3 text-sm text-ink-soft">
            <input
              type="checkbox"
              {...register('acceptTerms')}
              className="mt-0.5 h-4 w-4 rounded border-canvas-border accent-brand-500"
            />
            <span>
              I accept the{' '}
              <Link href="/legal/terms" className="text-brand-700 hover:underline">
                Terms of Service
              </Link>{' '}
              and{' '}
              <Link href="/legal/privacy" className="text-brand-700 hover:underline">
                Privacy Policy
              </Link>
              .
            </span>
          </label>
          {errors.acceptTerms && (
            <p className="text-xs text-red-600">{errors.acceptTerms.message}</p>
          )}

          {serverError && (
            <div className="rounded-lg border border-red-200 bg-red-50 px-3 py-2 text-sm text-red-700">
              {serverError}
            </div>
          )}

          <Button type="submit" loading={isSubmitting} fullWidth size="lg">
            Create account
          </Button>

          <p className="text-center text-sm text-ink-muted">
            Already have an account?{' '}
            <Link href="/login" className="text-brand-700 hover:underline">
              Sign in
            </Link>
          </p>
        </form>
      </Card>
    </Container>
  );
}
