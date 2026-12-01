/* ── API client ───────────────────────────────────────────────────────── */
const API = {
  // Throws the server's message. A 401 means the session cookie is missing or the server
  // was restarted (new token), so fall back to a plain instruction if the body is unreadable.
  async _fail(res) {
    const err = await res.json().catch(() => ({ message: res.statusText }));
    if (res.status === 401) {
      throw new Error(err.message || 'Session expired or not authorised. Use the URL printed in the console.');
    }
    throw new Error(err.message ?? `HTTP ${res.status}`);
  },

  // `signal` lets a caller abort a request a newer one has superseded.
  async _get(url, signal) {
    const res = await fetch(url, { headers: { 'Accept': 'application/json' }, signal });
    if (!res.ok) await this._fail(res);
    return res.json();
  },

  // State-changing calls need POST + the portal header; see Invoke-RequestRouter.ps1.
  async _post(url) {
    const res = await fetch(url, {
      method: 'POST',
      headers: { 'Accept': 'application/json', 'X-EntraTimeline': '1' }
    });
    if (!res.ok) await this._fail(res);
    return res.json();
  },

  searchUsers(q, signal) {
    return this._get(`/api/users/search?q=${encodeURIComponent(q)}`, signal);
  },

  getUser(userId) {
    return this._get(`/api/users/${userId}`);
  },

  exportUrl(userId, days, format, nonInteractive = false) {
    let url = `/api/export/${userId}?days=${days}&format=${format}`;
    if (nonInteractive) url += '&nonInteractive=true';
    return url;
  },

  getTimeline(userId, days = 30, { refresh = false, nonInteractive = false, categories = null, signal } = {}) {
    let url = `/api/timeline/${userId}?days=${days}`;
    if (categories && categories.length) url += `&categories=${categories.join(',')}`;
    if (refresh) url += '&refresh=true';
    if (nonInteractive) url += '&nonInteractive=true';
    return this._get(url, signal);
  },

  getCAPolicies() {
    return this._get('/api/ca-policies');
  },

  clearCache(userId = null) {
    const url = userId ? `/api/cache/clear?userId=${encodeURIComponent(userId)}` : '/api/cache/clear';
    return this._post(url);
  },

  getStatus() {
    return this._get('/api/status');
  },

  shutdown() {
    return this._post('/api/shutdown').catch(() => {});
  }
};
