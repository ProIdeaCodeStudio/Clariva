(() => {
  'use strict';
  const SUPABASE_URL = 'https://euadmjyyjtbbdyjgnoqg.supabase.co';
  const SUPABASE_KEY = 'sb_publishable_a3dhZzlwWPmFD9ixA6VuRg_MZC1X2Nj';
  const params = new URLSearchParams(location.search);
  const token = params.get('share') || '';
  const status = document.getElementById('shared-status');
  const title = document.getElementById('shared-title');
  const area = document.getElementById('shared-document-area');
  const warning = document.getElementById('shared-warning');
  const frame = document.getElementById('shared-pdf');
  let client = null;
  let refreshTimer = null;
  let lastSignedUrl = '';
  let lastSignedUrlAt = 0;

  function showMessage(message, isWarning = false) {
    status.textContent = message;
    warning.hidden = !isWarning;
    if (isWarning) warning.textContent = message;
  }
  function goToSignIn() {
    location.replace('index.html?share=' + encodeURIComponent(token) + '#step-3');
  }
  async function redeem() {
    if (!navigator.onLine) {
      area.hidden = true;
      showMessage('An internet connection is required to open and continue reading this shared document.', true);
      return;
    }
    showMessage('Verifying your access and preparing the document…');
    const { data, error } = await client.functions.invoke('document-share', {
      body: { action: 'redeem', token }
    });
    if (error) throw error;
    if (!data?.signed_url) throw new Error(data?.error || 'This sharing link is no longer available.');
    title.textContent = data.title || 'Shared document';
    // Keep the active viewer stable during normal heartbeat checks. Refresh
    // its signed URL only before the one-hour Storage URL expires.
    if (!lastSignedUrl || Date.now() - lastSignedUrlAt > 50 * 60 * 1000) {
      lastSignedUrl = data.signed_url;
      lastSignedUrlAt = Date.now();
      frame.src = data.signed_url;
    }
    area.hidden = false;
    showMessage('Your document is ready. Keep this page connected to the internet while reading.');
  }
  async function initialize() {
    if (!/^[A-Za-z0-9_-]{40,60}$/.test(token)) {
      title.textContent = 'Invalid sharing link';
      showMessage('This document-sharing link is invalid or incomplete.', true);
      return;
    }
    if (!navigator.onLine) {
      showMessage('Connect to the internet to open this shared document.', true);
      return;
    }
    if (!window.supabase?.createClient) throw new Error('Clariva authentication is unavailable. Refresh when connected.');
    client = window.supabase.createClient(SUPABASE_URL, SUPABASE_KEY, {
      auth: { persistSession: true, autoRefreshToken: true, detectSessionInUrl: true }
    });
    const { data, error } = await client.auth.getUser();
    if (error || !data?.user) {
      goToSignIn();
      return;
    }
    const { data: profile, error: profileError } = await client.from('students')
      .select('Verified, password_reset_required').eq('user_id', data.user.id).single();
    if (profileError || !profile) {
      title.textContent = 'Account access unavailable';
      showMessage('We could not confirm your Clariva account. Return to sign in and try again.', true);
      return;
    }
    if (profile.password_reset_required === true) {
      location.replace('reset-password.html?share=' + encodeURIComponent(token));
      return;
    }
    if (profile.Verified !== true) {
      title.textContent = 'Verify your email to continue';
      showMessage('Check your email and complete verification. The confirmation link will bring you back to this shared document; you do not need to find or reopen the original link.', true);
      return;
    }
    await redeem();
    clearInterval(refreshTimer);
    refreshTimer = setInterval(() => {
      if (navigator.onLine) redeem().catch(error => {
        area.hidden = true;
        showMessage(error.message || 'Your access could not be renewed. Reconnect and try again.', true);
      });
    }, 30000);
  }
  document.getElementById('shared-refresh').addEventListener('click', () => {
    if (!client) { initialize().catch(error => showMessage(error.message, true)); return; }
    redeem().catch(error => { area.hidden = true; showMessage(error.message || 'Unable to refresh document access.', true); });
  });
  document.getElementById('shared-home').addEventListener('click', () => location.assign('index.html'));
  window.addEventListener('offline', () => {
    area.hidden = true;
    showMessage('You are offline. Shared documents require an active internet connection. Reconnect to continue.', true);
  });
  window.addEventListener('online', () => {
    if (client) redeem().catch(error => showMessage(error.message || 'Unable to restore document access.', true));
    else initialize().catch(error => showMessage(error.message || 'Unable to connect.', true));
  });
  initialize().catch(error => {
    console.error('Shared document could not be opened:', error);
    showMessage(error.message || 'This document could not be opened. Check your connection and try again.', true);
  });
  window.addEventListener('beforeunload', () => clearInterval(refreshTimer));
})();