/** @type {import('next').NextConfig} */
const nextConfig = {
  // Produce a self-contained build for the Docker image
  output: 'standalone',
};

export default nextConfig;
