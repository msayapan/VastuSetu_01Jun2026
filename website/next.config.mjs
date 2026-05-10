/** @type {import('next').NextConfig} */
const nextConfig = {
  output: 'standalone',
  reactStrictMode: true,
  poweredByHeader: false,
  images: {
    remotePatterns: [
      {
        protocol: 'https',
        hostname: 'images.unsplash.com',
      },
      {
        protocol: 'https',
        hostname: 'cdn.vastusetu.com',
      },
      {
        protocol: 'https',
        hostname: 'vastusetu-assets.s3.ap-south-1.amazonaws.com',
      },
    ],
    formats: ['image/avif', 'image/webp'],
  },
  experimental: {
    typedRoutes: false,
  },
};

export default nextConfig;
