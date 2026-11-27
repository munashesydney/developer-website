const nextConfig = {
  // Fully static export: `next build` writes a self-contained site to ./out,
  // which the Dockerfile copies into nginx (no Node runtime at runtime).
  output: 'export',
  images: { unoptimized: true },
};

module.exports = nextConfig;
