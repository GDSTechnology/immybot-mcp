import { defineConfig } from 'vitest/config';

export default defineConfig({
  test: {
    environment: 'node',
    globals: true,
    // GDS: the vendored client (packages/node-immybot) runs its own suite with
    // its msw setup via `npm test -w @gdstechnology/node-immybot`.
    include: ['src/**/*.test.ts'],
  },
});