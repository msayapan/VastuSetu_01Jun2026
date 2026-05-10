// MOCK — replace when CMS or reviews API is wired up.
export interface Testimonial {
  id: string;
  name: string;
  role: string;
  city: string;
  quote: string;
  rating: number;
}

export const TESTIMONIALS: Testimonial[] = [
  {
    id: 't1',
    name: 'Anjali Mehta',
    role: 'Homebuyer',
    city: 'Bengaluru',
    quote:
      'I shortlisted three apartments in Indiranagar in a single afternoon. Every listing already had RERA verified — that confidence saved me weeks of paperwork.',
    rating: 5,
  },
  {
    id: 't2',
    name: 'Rohit Saxena',
    role: 'Seller',
    city: 'Pune',
    quote:
      'Listing my Hinjewadi plot took 15 minutes. The KYC pipeline auto-filled most of my profile from APISetu and inquiries started arriving the same day.',
    rating: 5,
  },
  {
    id: 't3',
    name: 'Kavya Iyer',
    role: 'Pro Agent',
    city: 'Chennai',
    quote:
      'The 5-star trust score gives my buyers a transparent way to evaluate builders. The fraud detection has flagged two listings I would have otherwise pursued.',
    rating: 4,
  },
];
