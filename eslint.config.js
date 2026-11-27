// Flat config (ESLint 9+). Next.js 16 removed `next lint`, so linting runs
// through the ESLint CLI directly -- see the "lint" script in package.json.
const coreWebVitals = require('eslint-config-next/core-web-vitals');

module.exports = [...coreWebVitals, { ignores: ['out/**', '.next/**', 'next-env.d.ts'] }];
