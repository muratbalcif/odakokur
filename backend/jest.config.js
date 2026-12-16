const base = { preset: 'ts-jest', testEnvironment: 'node' };
module.exports = {
  projects: [
    { ...base, displayName: 'unit', testMatch: ['<rootDir>/src/**/*.spec.ts'] },
    { ...base, displayName: 'e2e', testMatch: ['<rootDir>/test/**/*.e2e-spec.ts'], setupFiles: ['<rootDir>/test/env.ts'], globalSetup: '<rootDir>/test/setup.ts' },
  ],
  testTimeout: 30000,
};
