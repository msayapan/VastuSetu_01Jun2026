# VastuSetu Postman Collections

Postman collections for all 11 VastuSetu gateway APIs. Collections are **auto-generated** from each gateway's OpenAPI 3.1 spec — never edit them by hand.

## Source of truth

Each gateway maintains its OpenAPI spec at:
```
backend/<gateway>/src/main/resources/api-spec/openapi.yaml
```

The Postman collections in `collections/` are built from those specs via:
```bash
postman/scripts/generate-collections.sh
```

## Folder layout

```
postman/
├── README.md
├── environments/
│   ├── local.postman_environment.json   # http://localhost:<port>
│   ├── dev.postman_environment.json     # https://api-dev.vastusetu.com
│   └── prod.postman_environment.json    # https://api.vastusetu.com
├── collections/
│   ├── vs-user-gateway.postman_collection.json
│   ├── vs-authentication-gateway.postman_collection.json
│   └── ... (one per gateway, auto-generated)
└── scripts/
    └── generate-collections.sh
```

## Regenerating collections

After modifying any `openapi.yaml`:

```bash
cd postman
./scripts/generate-collections.sh
```

This requires Node.js and `openapi-to-postmanv2`:

```bash
npm install -g openapi-to-postmanv2
```

CI runs the same script on PRs that touch `openapi.yaml` and commits the regenerated JSON via a bot.

## Running collections

### Locally with Postman GUI
1. Postman → Import → drag `collections/*.json` and `environments/*.json`.
2. Select environment (top-right).
3. Run "Login" request first; it saves `accessToken` to env.
4. Subsequent requests use `{{accessToken}}` automatically.

### CLI (Newman) for smoke tests
```bash
newman run collections/vs-user-gateway.postman_collection.json \
       -e environments/local.postman_environment.json \
       --reporters cli,junit \
       --reporter-junit-export results.xml
```

## Auth flow in collections

Every collection has a pre-request script that auto-fetches a JWT token if `accessToken` is missing or expired:

```javascript
// In collection-level pre-request (auto-injected by generator)
const tokenExpiry = pm.environment.get('accessTokenExpiresAt');
if (!tokenExpiry || Date.now() > Number(tokenExpiry)) {
    pm.sendRequest({
        url: pm.environment.get('authBaseUrl') + '/auth/login',
        method: 'POST',
        header: { 'Content-Type': 'application/json' },
        body: { mode: 'raw', raw: JSON.stringify({
            email: pm.environment.get('testEmail'),
            password: pm.environment.get('testPassword')
        })}
    }, (err, res) => {
        if (!err && res.code === 200) {
            const data = res.json().data;
            pm.environment.set('accessToken', data.accessToken);
            pm.environment.set('accessTokenExpiresAt', String(Date.now() + 14 * 60 * 1000));
        }
    });
}
```

## Conventions

- Variable names: `{{baseUrl}}`, `{{authBaseUrl}}`, `{{accessToken}}`, `{{userId}}`, etc.
- Test users: defined in environment JSON (`testEmail`, `testPassword`) — **DO NOT** put production credentials here.
- Sample request bodies: pre-filled with realistic dummy data (Indian names, +91 phones, etc.)
