// Run the hub clone's shared E2E suite against an already running Angular
// app, from OUTSIDE both clones so neither is dirtied. Invocation, from the
// Angular clone for its node_modules (pin/README.md § the hub suite):
//
//   cd "$CONDUIT_ANGULAR_DIR" && TEST_MODE=fullstack \
//   NODE_PATH=$PWD/node_modules bunx playwright test \
//     -c <this repo>/conduit/pin/playwright.hub.config.ts --grep-invert @security
//
// NODE_PATH lets the hub's spec files (no node_modules of their own)
// resolve @playwright/test. Where the clones are: CONDUIT_HUB_DIR and
// CONDUIT_ANGULAR_DIR, defaulting to ~/dev/conduit-realworld and
// ~/dev/conduit-angular (the layout in pin/README.md § The pin), as
// sl/setup.clj does for the backend.
import { defineConfig } from '@playwright/test';
import * as os from 'os';
import * as path from 'path';

const hubDir =
  process.env.CONDUIT_HUB_DIR ?? path.join(os.homedir(), 'dev', 'conduit-realworld');
const angularDir =
  process.env.CONDUIT_ANGULAR_DIR ?? path.join(os.homedir(), 'dev', 'conduit-angular');
const specsDir = path.join(hubDir, 'specs', 'e2e');

// eslint-disable-next-line @typescript-eslint/no-var-requires
const { baseConfig } = require(path.join(specsDir, 'playwright.base'));

export default defineConfig({
  ...baseConfig,
  testDir: specsDir,
  reporter: 'list',
  use: {
    ...baseConfig.use,
    baseURL: 'http://localhost:4200',
  },
  webServer: {
    command: 'bun run start',
    cwd: angularDir,
    url: 'http://localhost:4200',
    reuseExistingServer: true,
    timeout: 120_000,
  },
});
