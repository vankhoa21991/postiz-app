# LinkedIn OAuth Redirect URI Setup

## Problems

### Problem 1: "The redirect_uri does not match the registered value"
You're getting this error when trying to add LinkedIn integration.

### Problem 2: "Bummer, something went wrong" with redirect to "localhost"
You see an error page saying "In five seconds, you will be redirected to: localhost" (missing the full URL).

## Solution

Based on your `docker-compose.yaml` configuration, your `FRONTEND_URL` is set to `http://localhost:5000`.

Postiz uses the following redirect URIs for LinkedIn:

1. **For LinkedIn Personal Profile:**
   ```
   http://localhost:5000/integrations/social/linkedin
   ```

2. **For LinkedIn Pages:**
   ```
   http://localhost:5000/integrations/social/linkedin-page
   ```

## Steps to Fix

1. **Go to LinkedIn Developer Portal:**
   - Visit: https://www.linkedin.com/developers/apps
   - Select your app (Client ID: `77k642bv1g8wnq`)

2. **Navigate to Auth Tab:**
   - Click on the "Auth" tab in your app settings

3. **Add Authorized Redirect URLs:**
   - In the "Authorized redirect URLs for your app" section, add both URLs:
     - `http://localhost:5000/integrations/social/linkedin`
     - `http://localhost:5000/integrations/social/linkedin-page`

4. **Save Changes:**
   - Click "Update" or "Save" to save your changes

5. **Wait a few minutes:**
   - LinkedIn sometimes takes a few minutes to propagate the changes

6. **Try Again:**
   - Go back to Postiz and try adding LinkedIn integration again

## Important Notes

- The redirect URIs must match **exactly** (including the protocol `http://`, no trailing slashes)
- If you're running Postiz on a different port or domain, update the `FRONTEND_URL` in `docker-compose.yaml` accordingly
- For production, you'll need to add your production domain URLs as well

## If Using a Different Domain/Port

If your Postiz is running on a different URL (e.g., `http://localhost:3000` or `https://yourdomain.com`), update the `FRONTEND_URL` in `docker-compose.yaml`:

```yaml
FRONTEND_URL: "http://localhost:3000"  # or your actual URL
```

Then add the corresponding redirect URIs to LinkedIn:
- `http://localhost:3000/integrations/social/linkedin`
- `http://localhost:3000/integrations/social/linkedin-page`

## Troubleshooting "Bummer, something went wrong" Error

If you're seeing "Bummer, something went wrong" with a redirect to just "localhost" (without the full URL), this usually means:

1. **LinkedIn App Products Not Enabled:**
   - Go to your LinkedIn app's "Products" tab
   - Make sure these products are enabled:
     - ✅ **Sign In with LinkedIn using OpenID Connect** (Required)
     - ✅ **Share on LinkedIn** (Required for posting)
     - ✅ **Marketing Developer Platform** (If posting to company pages)

2. **Redirect URI Still Not Matching:**
   - Double-check that the redirect URIs in LinkedIn match **exactly** (case-sensitive, no trailing slashes)
   - Remove any old/incorrect redirect URIs
   - Make sure you're using `http://` (not `https://`) for localhost

3. **App Permissions/Scopes:**
   - In the "Auth" tab, verify your app has the correct permissions
   - The required scopes are: `openid`, `profile`, `email`, `w_member_social`
   - For company pages, also need: `w_organization_social`
   - **Important:** Organization scopes (`w_organization_social`, `r_organization_social`, `rw_organization_admin`) require the **Marketing Developer Platform** product to be enabled
   - If you're getting errors, check if your app has access to all requested scopes

4. **Clear Browser Cache:**
   - Clear your browser cache and cookies for LinkedIn
   - Try in an incognito/private window

5. **Verify Environment Variables:**
   - Check that `FRONTEND_URL` is correctly set in your container:
     ```bash
     docker compose exec postiz env | grep FRONTEND_URL
     ```
   - Should show: `FRONTEND_URL=http://localhost:5000`

6. **Restart the Container:**
   - After making changes to LinkedIn app settings, restart Postiz:
     ```bash
     docker compose restart postiz
     ```

7. **Check Browser Console/Network Tab:**
   - Open Developer Tools (F12) → Network tab
   - Try adding LinkedIn again
   - Look for the LinkedIn OAuth authorization request
   - Check the response for any error messages or error parameters
   - The error might be in the URL parameters (e.g., `?error=...&error_description=...`)

8. **Marketing Developer Platform Product:**
   - If you're trying to post to company pages, you need the **Marketing Developer Platform** product enabled
   - Go to Products tab → Look for "Marketing Developer Platform" or "Marketing API"
   - Request access if it's not already enabled
   - This is required for organization-related scopes

## Common LinkedIn App Configuration Checklist

- [ ] App created and Client ID/Secret obtained
- [ ] **Products tab:** "Sign In with LinkedIn using OpenID Connect" enabled
- [ ] **Products tab:** "Share on LinkedIn" enabled
- [ ] **Auth tab:** Redirect URIs added exactly as:
  - `http://localhost:5000/integrations/social/linkedin`
  - `http://localhost:5000/integrations/social/linkedin-page`
- [ ] **Auth tab:** No trailing slashes in redirect URIs
- [ ] Environment variables set correctly in docker-compose.yaml
- [ ] Container restarted after any changes

