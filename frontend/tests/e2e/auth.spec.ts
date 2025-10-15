import { test, expect } from '@playwright/test';

test.describe('authentication', () => {
  test('renders login view and navigates to registration', async ({ page }) => {
    await page.goto('/login');

    await expect(page.getByRole('heading', { name: /welcome back/i })).toBeVisible();
    await expect(page.getByLabel(/email/i)).toBeVisible();
    await expect(page.getByLabel(/password/i)).toBeVisible();

    await page.getByRole('link', { name: /create one/i }).click();

    await expect(page).toHaveURL(/\/register$/);
    await expect(page.getByRole('heading', { name: /create an account/i })).toBeVisible();
  });
});
