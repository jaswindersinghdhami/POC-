import { test, expect } from '@playwright/test';

const conversationResponse = [
  {
    id: 'conv-1',
    title: 'Product Standup',
    participants: [
      { id: 'user-1', displayName: 'Test User' },
      { id: 'user-2', displayName: 'Jane Example' }
    ],
    updatedAt: new Date().toISOString(),
    lastMessage: {
      id: 'msg-2',
      conversationId: 'conv-1',
      body: 'Uploading the latest assets.',
      sentAt: new Date().toISOString(),
      sender: { id: 'user-2', displayName: 'Jane Example' }
    }
  }
];

const messagesResponse = [
  {
    id: 'msg-1',
    conversationId: 'conv-1',
    body: 'Hey team, here are the notes from yesterday.',
    sentAt: new Date(Date.now() - 1000 * 60 * 60).toISOString(),
    sender: { id: 'user-2', displayName: 'Jane Example' }
  },
  {
    id: 'msg-2',
    conversationId: 'conv-1',
    body: 'Roadmap deck attached.',
    sentAt: new Date().toISOString(),
    sender: { id: 'user-2', displayName: 'Jane Example' },
    media: {
      id: 'media-1',
      url: 'https://example.com/roadmap-deck.pdf',
      fileName: 'Roadmap deck.pdf',
      mimeType: 'application/pdf',
      expiresAt: new Date(Date.now() + 6 * 60 * 60 * 1000).toISOString()
    }
  }
];

test.describe('chat view', () => {
  test.beforeEach(async ({ page }) => {
    await page.addInitScript(({ token, user }) => {
      window.localStorage.setItem(
        'chat-auth',
        JSON.stringify({
          state: {
            token,
            user
          },
          version: 0
        })
      );
    }, {
      token: 'test-token',
      user: {
        id: 'user-1',
        email: 'test@example.com',
        name: 'Test User'
      }
    });

    await page.route('**/api/chat/conversations', async (route) => {
      await route.fulfill({
        status: 200,
        contentType: 'application/json',
        body: JSON.stringify(conversationResponse)
      });
    });

    await page.route('**/api/chat/conversations/conv-1/messages', async (route, request) => {
      if (request.method() === 'GET') {
        await route.fulfill({
          status: 200,
          contentType: 'application/json',
          body: JSON.stringify(messagesResponse)
        });
        return;
      }

      if (request.method() === 'POST') {
        const savedMessage = {
          id: 'msg-3',
          conversationId: 'conv-1',
          body: 'Hello team',
          sentAt: new Date().toISOString(),
          sender: { id: 'user-1', displayName: 'Test User' }
        };

        await route.fulfill({
          status: 200,
          contentType: 'application/json',
          body: JSON.stringify(savedMessage)
        });
        return;
      }

      await route.fallback();
    });

    await page.route('**/api/chat/conversations/conv-1/typing', async (route) => {
      await route.fulfill({ status: 204 });
    });
  });

  test('displays conversations, media metadata and sends a message', async ({ page }) => {
    await page.goto('/chat');

    await expect(page.getByRole('heading', { name: 'Product Standup' })).toBeVisible();
    await expect(page.getByText('Roadmap deck.pdf')).toBeVisible();
    await expect(page.getByText(/Expires in/)).toBeVisible();

    const textArea = page.getByPlaceholder('Write a message');
    await textArea.click();
    await textArea.fill('Hello team');

    await page.keyboard.press('Enter');

    await expect(page.getByText('Hello team')).toBeVisible();
  });
});
