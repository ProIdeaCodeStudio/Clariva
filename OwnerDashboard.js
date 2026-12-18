/* ============================================================
   CLARIVA — OWNER DASHBOARD
   Owner-only account directory and role management.
   The server-side RPCs enforce owner privileges independently
   of this interface. Never use direct client-side Role updates.
   ============================================================ */
(() => {
  'use strict';

  const byId = id => document.getElementById(id);
  let accounts = [];
  let currentUserId = null;
  let busy = false;
  let selectedFilter = 'all';

  function setStatus(message, state = 'info') {
    const node = byId('owner-account-status');
    if (!node) return;
    node.textContent = message;
    node.dataset.state = state;
  }

  function setRoleStatus(message, state = 'info') {
    const node = byId('owner-role-status');
    if (!node) return;
    node.textContent = message;
    node.dataset.state = state;
  }

  function setMetric(id, value) {
    const node = byId(id);
    if (node) node.textContent = Number(value || 0).toLocaleString();
  }

  function updateMetrics() {
    setMetric('owner-total-accounts', accounts.length);
    setMetric('owner-student-accounts', accounts.filter(a => String(a.role || '').toLowerCase() === 'student').length);
    setMetric('owner-admin-accounts', accounts.filter(a => String(a.role || '').toLowerCase() === 'admin').length);
    setMetric('owner-owner-accounts', accounts.filter(a => String(a.role || '').toLowerCase() === 'owner').length);
    setMetric('owner-verified-accounts', accounts.filter(a => a.verified === true).length);
  }

  function populateDirectoryFilters() {
    const populate = (id, values, firstLabel) => {
      const select = byId(id);
      if (!select) return;
      const previous = select.value || 'all';
      const unique = [...new Set(values.map(value => String(value || '').trim()).filter(Boolean))]
        .sort((a,b) => a.localeCompare(b, undefined, {numeric:true,sensitivity:'base'}));
      select.replaceChildren(new Option(firstLabel, 'all'));
      unique.forEach(value => select.add(new Option(value, value)));
      select.value = unique.includes(previous) ? previous : 'all';
    };
    populate('owner-filter-level', accounts.map(a => a.level), 'All levels');
    populate('owner-filter-department', accounts.map(a => a.department), 'All departments');
  }

  function makeCell(text) {
    const cell = document.createElement('td');
    cell.textContent = text == null || text === '' ? '—' : String(text);
    return cell;
  }

  function showDirectory() {
    const directory = byId('owner-account-directory');
    const details = byId('owner-account-details');
    if (directory) directory.hidden = false;
    if (details) details.hidden = true;
    selectedAccountId = null;
  }

  let selectedAccountId = null;

  function renderAccounts() {
    const body = byId('owner-account-list');
    if (!body) return;
    const query = (byId('owner-account-search')?.value || '').trim().toLocaleLowerCase();
    const verificationFilter = byId('owner-filter-verification')?.value || 'all';
    const activityFilter = byId('owner-filter-activity')?.value || 'all';
    const levelFilter = byId('owner-filter-level')?.value || 'all';
    const departmentFilter = byId('owner-filter-department')?.value || 'all';
    const now = Date.now();
    const filtered = accounts.filter(account => {
      const nameMatch = String(account.full_name || '').toLocaleLowerCase().includes(query);
      const role = String(account.role || 'student').toLowerCase();
      const roleMatch = selectedFilter === 'all'
        || (selectedFilter === 'admin' && role === 'admin')
        || (selectedFilter === 'student' && role === 'student')
        || (selectedFilter === 'course_rep' && account.has_course_rep_appointment === true);
      const verificationMatch = verificationFilter === 'all'
        || (verificationFilter === 'verified' && account.verified === true)
        || (verificationFilter === 'unverified' && account.verified !== true);
      const levelMatch = levelFilter === 'all' || String(account.level || '') === levelFilter;
      const departmentMatch = departmentFilter === 'all' || String(account.department || '') === departmentFilter;
      const lastActive = account.last_login_at ? new Date(account.last_login_at).getTime() : NaN;
      const age = Number.isFinite(lastActive) ? now - lastActive : Infinity;
      const activityMatch = activityFilter === 'all'
        || (activityFilter === 'never' && !Number.isFinite(lastActive))
        || (activityFilter === '24h' && age <= 24 * 60 * 60 * 1000)
        || (activityFilter === '7d' && age <= 7 * 24 * 60 * 60 * 1000)
        || (activityFilter === '30d' && age <= 30 * 24 * 60 * 60 * 1000)
        || (activityFilter === 'inactive' && age > 30 * 24 * 60 * 60 * 1000);
      return nameMatch && roleMatch && verificationMatch && levelMatch && departmentMatch && activityMatch;
    });
    body.replaceChildren();

    if (!filtered.length) {
      const row = document.createElement('tr');
      const cell = makeCell(query ? 'No matching accounts.' : 'No accounts in this filter.');
      cell.colSpan = 2;
      row.appendChild(cell);
      body.appendChild(row);
      setStatus('No accounts match the current search and filter.');
      return;
    }

    filtered.forEach(account => {
      const row = document.createElement('tr');
      const nameCell = document.createElement('td');
      const nameButton = document.createElement('button');
      nameButton.type = 'button';
      nameButton.className = 'owner-account-name-button';
      nameButton.textContent = account.full_name || 'Unnamed account';
      nameButton.addEventListener('click', () => openAccountDetails(account));
      nameButton.setAttribute('aria-label', 'View details for ' + (account.full_name || 'unnamed account'));
      nameCell.appendChild(nameButton);

      const verificationCell = document.createElement('td');
      const verification = document.createElement('span');
      verification.className = 'owner-verification-status';
      verification.textContent = account.verified ? 'Verified' : 'Not verified';
      verificationCell.appendChild(verification);
      row.append(nameCell, verificationCell);
      body.appendChild(row);
    });
    setStatus(filtered.length + ' account(s) shown.');
  }

  function addDetailItem(grid, label, value, href = null) {
    const item = document.createElement('div');
    item.className = 'owner-detail-item';
    const caption = document.createElement('span');
    caption.className = 'owner-detail-label';
    caption.textContent = label;
    const valueNode = document.createElement(href ? 'a' : 'span');
    valueNode.className = 'owner-detail-value';
    valueNode.textContent = value == null || value === '' ? '—' : String(value);
    if (href) {
      valueNode.href = href;
      if (href.startsWith('https://')) {
        valueNode.target = '_blank';
        valueNode.rel = 'noopener noreferrer';
      }
    }
    item.append(caption, valueNode);
    grid.appendChild(item);
  }

  function displayDate(value, withTime = true) {
    if (!value) return 'Never';
    const date = new Date(value);
    return Number.isNaN(date.getTime()) ? '—' : date.toLocaleString(undefined, withTime
      ? {dateStyle:'medium',timeStyle:'short'}
      : {dateStyle:'medium'});
  }

  function monthYear(month, year) {
    if (!month || !year) return '—';
    return new Date(Number(year), Number(month) - 1, 1).toLocaleDateString(undefined, {month:'long',year:'numeric'});
  }

  async function openAccountDetails(account) {
    const directory = byId('owner-account-directory');
    const details = byId('owner-account-details');
    const content = byId('owner-account-detail-content');
    if (!details || !content) return;
    selectedAccountId = account.user_id;
    directory.hidden = true;
    details.hidden = false;
    content.replaceChildren();
    const loading = document.createElement('p');
    loading.className = 'owner-detail-empty';
    loading.textContent = 'Loading account details…';
    content.appendChild(loading);

    try {
      const {data,error} = await supabaseClient.rpc('owner_get_account_details',{target_user_id:account.user_id});
      if (error) throw error;
      const detail = data && typeof data === 'object' ? data : null;
      if (!detail || detail.user_id !== account.user_id) throw new Error('Account details were not returned.');
      content.replaceChildren();

      const title = document.createElement('h3');
      title.className = 'owner-detail-heading';
      title.textContent = detail.full_name || 'Account details';
      const subtitle = document.createElement('p');
      subtitle.className = 'owner-detail-subtitle';
      subtitle.textContent = String(detail.role || 'student').toUpperCase() + ' ACCOUNT · ' + (detail.verified ? 'VERIFIED' : 'NOT VERIFIED');
      content.append(title,subtitle);

      const grid = document.createElement('div');
      grid.className = 'owner-detail-grid';
      addDetailItem(grid,'Email address',detail.email,detail.email ? 'mailto:'+detail.email : null);
      addDetailItem(grid,'Phone number',detail.phone,detail.phone ? 'tel:'+String(detail.phone).replace(/[^+\d]/g,'') : null);
      addDetailItem(grid,'Last dashboard login',displayDate(detail.last_login_at));
      addDetailItem(grid,'Last authentication sign-in',displayDate(detail.last_auth_sign_in_at));
      addDetailItem(grid,'Account created',displayDate(detail.created_at,false));
      addDetailItem(grid,'Academic level',detail.level);
      addDetailItem(grid,'Department',detail.department);
      addDetailItem(grid,'Academic level confirmed',displayDate(detail.academic_level_confirmed_at,false));
      addDetailItem(grid,'Level started',monthYear(detail.academic_level_started_month,detail.academic_level_started_year));
      addDetailItem(grid,'Expected level completion',monthYear(detail.expected_level_completion_month,detail.expected_level_completion_year));
      content.appendChild(grid);

      const contact = document.createElement('div');
      contact.className = 'owner-detail-contact';
      if (detail.email) {
        const email = document.createElement('a'); email.className='admin-button admin-button-secondary'; email.href='mailto:'+detail.email; email.textContent='Send email'; contact.appendChild(email);
      }
      const digits = String(detail.phone || '').replace(/\D/g,'');
      if (digits) {
        const call = document.createElement('a'); call.className='admin-button admin-button-secondary'; call.href='tel:'+String(detail.phone).replace(/[^+\d]/g,''); call.textContent='Call phone'; contact.appendChild(call);
        const whatsapp = document.createElement('a'); whatsapp.className='admin-button admin-button-secondary'; whatsapp.href='https://wa.me/'+digits; whatsapp.target='_blank'; whatsapp.rel='noopener noreferrer'; whatsapp.textContent='WhatsApp'; contact.appendChild(whatsapp);
      }
      if (contact.childElementCount) content.appendChild(contact);

      const appointmentHeading = document.createElement('h3');
      appointmentHeading.className='admin-overview-subtitle';
      appointmentHeading.textContent='Course representative appointments';
      content.appendChild(appointmentHeading);
      const appointments = Array.isArray(detail.course_rep_appointments) ? detail.course_rep_appointments : [];
      if (!appointments.length) {
        const empty=document.createElement('p');empty.className='owner-detail-empty';empty.textContent='No course-representative appointments recorded.';content.appendChild(empty);
      } else {
        appointments.forEach(appointment=>{
          const card=document.createElement('article');card.className='owner-detail-appointment';
          const heading=document.createElement('strong');heading.textContent=(appointment.course_code||'Course')+' · '+(appointment.level||'Level')+' Level';
          const scope=document.createElement('p');scope.textContent=(appointment.department||'Department not specified')+' · '+monthYear(appointment.start_month,appointment.start_year)+' to '+monthYear(appointment.end_month,appointment.end_year);
          const state=document.createElement('p');state.textContent=appointment.revoked_at?'Revoked on '+displayDate(appointment.revoked_at,false):'Not revoked';
          card.append(heading,scope,state);content.appendChild(card);
        });
      }

      const isProtected = String(detail.role||'').toLowerCase()==='owner' || detail.user_id===currentUserId;
      if (!isProtected) {
        const controls=document.createElement('section');controls.className='owner-detail-controls';
        const controlsTitle=document.createElement('h3');controlsTitle.textContent='Account controls';controls.appendChild(controlsTitle);
        const roleSelect=document.createElement('select');roleSelect.setAttribute('aria-label','Account role');
        [['student','Student'],['admin','Administrator']].forEach(([value,label])=>{const option=document.createElement('option');option.value=value;option.textContent=label;option.selected=String(detail.role||'student').toLowerCase()===value;roleSelect.appendChild(option);});
        const saveRole=document.createElement('button');saveRole.type='button';saveRole.className='admin-button admin-button-secondary';saveRole.textContent='Save role';saveRole.addEventListener('click',()=>changeRole(detail,roleSelect.value,saveRole));
        const verification=document.createElement('button');verification.type='button';verification.className='admin-button admin-button-secondary';verification.textContent=detail.verified?'Revoke verification':'Verify account';verification.addEventListener('click',()=>changeAccountStatus(detail,!detail.verified,verification));
        const remove=document.createElement('button');remove.type='button';remove.className='admin-button admin-button-danger';remove.textContent='Remove account';remove.addEventListener('click',()=>removeAccount(detail,remove));
        const actions=document.createElement('div');actions.className='owner-detail-actions';actions.append(roleSelect,saveRole,verification,remove);controls.appendChild(actions);content.appendChild(controls);
      } else {
        const note=document.createElement('p');note.className='owner-detail-empty';note.textContent=detail.user_id===currentUserId?'Your owner account is protected from changes here.':'Owner accounts are protected from changes here.';content.appendChild(note);
      }
    } catch (error) {
      console.error('Clariva owner account details error:',error);
      content.replaceChildren();
      const message=document.createElement('p');message.className='owner-detail-empty';message.textContent=window.clarivaFriendlyError?.(error,'Account details could not be loaded. Try again.')||'Account details could not be loaded. Try again.';
      content.appendChild(message);
    }
  }

  async function loadAccounts() {
    if (typeof supabaseClient === 'undefined' || !supabaseClient) {
      setStatus('Account service is unavailable. Refresh and try again.', 'error');
      return;
    }
    const refresh = byId('owner-refresh-accounts');
    if (refresh) refresh.disabled = true;
    setStatus('Loading account directory…');
    try {
      const { data: authData, error: authError } = await supabaseClient.auth.getUser();
      if (authError || !authData?.user) throw authError || new Error('Your session has expired.');
      currentUserId = authData.user.id;

      const { data, error } = await supabaseClient.rpc('owner_list_accounts_directory_v2');
      if (error) throw error;
      accounts = Array.isArray(data) ? data : [];
      updateMetrics();
      populateDirectoryFilters();
      populateOwnerMetricsUsers();
      renderAccounts();
      setRoleStatus('Account directory is up to date.');
    } catch (error) {
      console.error('Clariva owner account directory error:', error);
      accounts = [];
      updateMetrics();
      renderAccounts();
      setStatus(window.clarivaFriendlyError?.(error, 'Unable to load accounts. Refresh and try again.') || 'Unable to load accounts. Refresh and try again.', 'error');
      setRoleStatus('Owner permissions could not be confirmed.', 'error');
    } finally {
      if (refresh) refresh.disabled = false;
    }
  }

  async function changeRole(account, requestedRole, button) {
    if (busy) return;
    const oldRole = String(account.role || 'student').toLowerCase();
    const nextRole = String(requestedRole || '').toLowerCase();
    if (!['student', 'admin'].includes(nextRole) || nextRole === oldRole) return;
    const label = account.full_name || account.email || 'this account';
    const action = nextRole === 'admin' ? 'promote to Administrator' : 'change to Student';
    if (!window.confirm('Are you sure you want to ' + action + ' for ' + label + '?')) return;

    busy = true;
    if (button) button.disabled = true;
    setRoleStatus('Saving account role…');
    try {
      const { error } = await supabaseClient.rpc('owner_set_account_role', {
        target_user_id: account.user_id,
        requested_role: nextRole
      });
      if (error) throw error;
      setRoleStatus('Role updated successfully.', 'success');
      await loadAccounts();
      showDirectory();
    } catch (error) {
      console.error('Clariva owner role update error:', error);
      setRoleStatus(window.clarivaFriendlyError?.(error, 'The role could not be updated. Try again.') || 'The role could not be updated. Try again.', 'error');
    } finally {
      busy = false;
      if (button) button.disabled = false;
    }
  }


  async function changeAccountStatus(account, verified, button) {
    if (busy) return;
    const label = account.full_name || account.email || 'this account';
    const action = verified ? 'verify' : 'revoke verification for';
    if (!window.confirm('Are you sure you want to ' + action + ' ' + label + '?')) return;
    busy = true;
    if (button) button.disabled = true;
    setRoleStatus('Updating account status…');
    try {
      const { error } = await supabaseClient.rpc('owner_set_account_status', {
        target_user_id: account.user_id,
        requested_verified: verified
      });
      if (error) throw error;
      setRoleStatus('Account verification status updated.', 'success');
      await loadAccounts();
      showDirectory();
    } catch (error) {
      console.error('Clariva owner account status error:', error);
      setRoleStatus(window.clarivaFriendlyError?.(error, 'The account status could not be updated. Try again.') || 'The account status could not be updated. Try again.', 'error');
    } finally {
      busy = false;
      if (button) button.disabled = false;
    }
  }

  async function removeAccount(account, button) {
    if (busy) return;
    const label = account.full_name || account.email || 'this account';
    const email = String(account.email || '').trim();
    if (!email) {
      setRoleStatus('This account has no email address available for removal confirmation.', 'error');
      return;
    }
    if (!window.confirm('Permanently remove ' + label + ' (' + email + ')? This deletes the account and cannot be undone.')) return;
    const confirmation = window.prompt('To confirm, enter the account email address exactly:');
    if (confirmation === null || confirmation.trim().toLowerCase() !== email.toLowerCase()) {
      setRoleStatus('Removal cancelled: the email confirmation did not match.', 'error');
      return;
    }
    busy = true;
    if (button) button.disabled = true;
    setRoleStatus('Removing account…');
    try {
      const { error } = await supabaseClient.rpc('owner_remove_account', {
        target_user_id: account.user_id
      });
      if (error) throw error;
      accounts = accounts.filter(item => item.user_id !== account.user_id);
      updateMetrics();
      renderAccounts();
      showDirectory();
      setRoleStatus('Account permanently removed.', 'success');
    } catch (error) {
      console.error('Clariva owner account removal error:', error);
      setRoleStatus(window.clarivaFriendlyError?.(error, 'The account could not be removed. Try again.') || 'The account could not be removed. Try again.', 'error');
    } finally {
      busy = false;
      if (button) button.disabled = false;
    }
  }


  async function loadActivity() {
    const refresh = byId('owner-refresh-activity');
    const status = byId('owner-activity-status');
    const chart = byId('owner-daily-views-chart');
    if (refresh) refresh.disabled = true;
    if (status) status.textContent = 'Loading aggregate activity…';
    try {
      const { data, error } = await supabaseClient.rpc('owner_activity_overview');
      if (error) throw error;
      const summary = Array.isArray(data) ? data[0] : data;
      if (!summary) throw new Error('No activity summary was returned.');
      setMetric('owner-views-7d', summary.views_last_7_days);
      setMetric('owner-views-30d', summary.views_last_30_days);
      setMetric('owner-unique-viewers-7d', summary.unique_viewers_last_7_days);
      setMetric('owner-offline-saves', summary.total_offline_saves);
      const days = Array.isArray(summary.daily_views) ? summary.daily_views : [];
      if (chart) {
        chart.replaceChildren();
        if (!days.length) {
          const empty = document.createElement('p');
          empty.className = 'admin-muted';
          empty.textContent = 'No activity data is available yet.';
          chart.appendChild(empty);
        } else {
          const maximum = Math.max(1, ...days.map(day => Number(day.views || 0)));
          days.forEach(day => {
            const row = document.createElement('div');
            row.className = 'owner-daily-view-row';
            const label = document.createElement('span');
            label.className = 'owner-daily-view-label';
            label.textContent = String(day.label || day.date || '—');
            const track = document.createElement('div');
            track.className = 'owner-daily-view-track';
            const bar = document.createElement('div');
            bar.className = 'owner-daily-view-bar';
            bar.style.width = (Math.max(0, Number(day.views || 0)) / maximum * 100) + '%';
            track.appendChild(bar);
            const value = document.createElement('span');
            value.className = 'owner-daily-view-value';
            value.textContent = Number(day.views || 0).toLocaleString();
            row.append(label, track, value);
            chart.appendChild(row);
          });
        }
      }
      if (status) status.textContent = 'Activity summary refreshed successfully.';
    } catch (error) {
      console.error('Clariva owner activity overview error:', error);
      if (status) {
        status.textContent = window.clarivaFriendlyError?.(error, 'Unable to load platform activity. Try again.') || 'Unable to load platform activity. Try again.';
        status.dataset.state = 'error';
      }
    } finally {
      if (refresh) refresh.disabled = false;
    }
  }

  function initializeOwnerSectionNavigation() {
    const main = byId('owner-dashboard');
    const nav = byId('clariva-nav-menu');
    if (!main || !nav) return;

    const sections = Array.from(main.querySelectorAll(':scope > .admin-panel[id]'));
    const showSection = (id, updateHistory = false, scroll = true) => {
      const target = sections.find(section => section.id === id) || byId('owner-overview');
      if (!target) return;
      sections.forEach(section => { section.hidden = section !== target; });
      if (updateHistory && window.location.hash !== '#' + target.id) {
        history.pushState({ ...(history.state || {}), clarivaOwnerSection: target.id }, '', window.location.pathname + window.location.search + '#' + target.id);
      }
      if (scroll) target.scrollIntoView({ behavior: 'smooth', block: 'start' });
    };

    nav.querySelectorAll('a[href^="#"]').forEach(link => {
      link.addEventListener('click', event => {
        event.preventDefault();
        const id = link.getAttribute('href').slice(1);
        showSection(id, true);
        nav.hidden = true;
        byId('clariva-menu-toggle')?.setAttribute('aria-expanded', 'false');
      });
    });

    const initialSection = decodeURIComponent(window.location.hash.replace(/^#/, ''));
    const validInitialSection = sections.some(section => section.id === initialSection)
      ? initialSection
      : 'owner-overview';
    showSection(validInitialSection, false, Boolean(window.location.hash));
    window.addEventListener('popstate', () => {
      const sectionId = decodeURIComponent(window.location.hash.replace(/^#/, ''));
      showSection(sectionId || 'owner-overview', false, true);
    });
  }

  function setExtractionMetric(id, value) {
    const node = byId(id);
    if (node) node.textContent = Number(value || 0).toLocaleString();
  }

  function displayExtractionDate(value) {
    if (!value) return '—';
    const date = new Date(value);
    return Number.isNaN(date.getTime()) ? '—' : date.toLocaleString(undefined, {dateStyle:'medium',timeStyle:'short'});
  }

  function renderExtractionRows(rows) {
    const body = byId('owner-extraction-list');
    if (!body) return;
    body.replaceChildren();
    if (!Array.isArray(rows) || !rows.length) {
      const row = document.createElement('tr');
      const cell = makeCell('No extraction activity has been recorded yet.');
      cell.colSpan = 4;
      row.appendChild(cell);
      body.appendChild(row);
      return;
    }
    rows.forEach(item => {
      const row = document.createElement('tr');
      row.append(
        makeCell(item.resource_title || item.file_name || 'Untitled resource'),
        makeCell(item.processing_status || item.status || 'Unknown'),
        makeCell(item.attempt_count == null ? '—' : item.attempt_count),
        makeCell(displayExtractionDate(item.updated_at || item.processed_at || item.created_at))
      );
      body.appendChild(row);
    });
  }

  async function loadExtractionOverview() {
    const refresh = byId('owner-refresh-extractions');
    const status = byId('owner-extraction-status');
    if (refresh) refresh.disabled = true;
    if (status) {
      status.textContent = 'Loading private extraction metrics…';
      status.dataset.state = 'info';
    }
    try {
      // This owner-only RPC is introduced with the extraction pipeline migration.
      // It returns aggregate counts plus a limited recent-activity list; no raw
      // extracted text, signed URLs or document contents are returned here.
      const {data,error} = await supabaseClient.rpc('owner_learning_extraction_overview');
      if (error) throw error;
      const summary = Array.isArray(data) ? data[0] : data;
      if (!summary) throw new Error('No extraction summary was returned.');
      setExtractionMetric('owner-extract-completed', summary.completed_total);
      setExtractionMetric('owner-extract-first-pass', summary.completed_first_attempt);
      setExtractionMetric('owner-extract-recovered', summary.completed_after_retry);
      setExtractionMetric('owner-extract-failed', summary.failed_after_retries);
      setExtractionMetric('owner-extract-pending', summary.queued_or_processing);
      renderExtractionRows(summary.recent_activity || []);
      if (status) {
        status.textContent = 'Extraction overview refreshed successfully.';
        status.dataset.state = 'success';
      }
    } catch (error) {
      console.error('Clariva owner extraction overview error:', error);
      if (status) {
        status.textContent = window.clarivaFriendlyError?.(error, 'Extraction reporting is not connected yet. The owner-only reporting RPC must be deployed with the processing pipeline.') || 'Extraction reporting is not connected yet.';
        status.dataset.state = 'error';
      }
    } finally {
      if (refresh) refresh.disabled = false;
    }
  }

  function renderAIProviderRows(rows) {
    const body = byId('owner-ai-provider-list');
    if (!body) return;
    body.replaceChildren();
    if (!Array.isArray(rows) || !rows.length) {
      const row = document.createElement('tr');
      const cell = makeCell('No provider usage has been recorded in this window.');
      cell.colSpan = 6;
      row.appendChild(cell);
      body.appendChild(row);
      return;
    }
    rows.forEach(item => {
      const row = document.createElement('tr');
      row.append(
        makeCell(item.provider),
        makeCell(item.model),
        makeCell(item.requests),
        makeCell(String(item.successes || 0) + ' / ' + String(item.failures || 0)),
        makeCell(Number(item.input_tokens || 0).toLocaleString() + ' / ' + Number(item.output_tokens || 0).toLocaleString()),
        makeCell(Number(item.average_latency_ms || 0).toLocaleString() + ' ms')
      );
      body.appendChild(row);
    });
  }

  function renderAIDailyRows(rows) {
    const body = byId('owner-ai-daily-list');
    if (!body) return;
    body.replaceChildren();
    if (!Array.isArray(rows) || !rows.length) {
      const row = document.createElement('tr');
      const cell = makeCell('No daily provider usage has been recorded in this window.');
      cell.colSpan = 6;
      row.appendChild(cell);
      body.appendChild(row);
      return;
    }
    rows.forEach(item => {
      const row = document.createElement('tr');
      row.append(
        makeCell(item.day),
        makeCell(item.provider),
        makeCell(item.requests),
        makeCell(String(item.successes || 0) + ' / ' + String(item.failures || 0)),
        makeCell(Number(item.input_tokens || 0).toLocaleString() + ' / ' + Number(item.output_tokens || 0).toLocaleString()),
        makeCell(Number(item.estimated_neurons || 0).toLocaleString(undefined, { maximumFractionDigits: 2 }))
      );
      body.appendChild(row);
    });
  }

  function renderAIRecentRows(rows) {
    const body = byId('owner-ai-recent-list');
    if (!body) return;
    body.replaceChildren();
    if (!Array.isArray(rows) || !rows.length) {
      const row = document.createElement('tr');
      const cell = makeCell('No provider attempts have been recorded in this window.');
      cell.colSpan = 6;
      row.appendChild(cell);
      body.appendChild(row);
      return;
    }
    rows.forEach(item => {
      const row = document.createElement('tr');
      row.append(
        makeCell(String(item.provider || 'Unknown') + ' / ' + String(item.model || 'Unknown model')),
        makeCell(item.success === true ? 'Succeeded' : 'Failed'),
        makeCell(item.http_status || '—'),
        makeCell(Number(item.prompt_tokens || 0).toLocaleString() + ' / ' + Number(item.completion_tokens || 0).toLocaleString()),
        makeCell(Number(item.latency_ms || 0).toLocaleString() + ' ms'),
        makeCell(displayExtractionDate(item.created_at))
      );
      body.appendChild(row);
    });
  }

  async function loadAIUsageOverview() {
    const refresh = byId('owner-ai-usage-refresh');
    const status = byId('owner-ai-usage-status');
    if (refresh) refresh.disabled = true;
    if (status) {
      status.textContent = 'Loading private AI provider usage…';
      status.dataset.state = 'info';
    }
    try {
      const days = Math.max(1, Math.min(30, Number(byId('owner-ai-usage-days')?.value || 7)));
      const { data, error } = await supabaseClient.rpc('owner_clariva_ai_usage_overview', { p_days: days });
      if (error) throw error;
      const summary = Array.isArray(data) ? data[0] : data;
      if (!summary) throw new Error('No AI usage summary was returned.');
      setExtractionMetric('owner-ai-total-requests', summary.total_requests);
      setExtractionMetric('owner-ai-successful-requests', summary.successful_requests);
      setExtractionMetric('owner-ai-failed-requests', summary.failed_requests);
      setExtractionMetric('owner-ai-total-tokens', summary.total_tokens);
      setExtractionMetric('owner-ai-input-tokens', summary.input_tokens);
      setExtractionMetric('owner-ai-output-tokens', summary.output_tokens);
      const neurons = Number(summary.estimated_cloudflare_neurons || 0);
      const neuronNode = byId('owner-ai-cloudflare-neurons');
      if (neuronNode) neuronNode.textContent = neurons.toLocaleString(undefined, { maximumFractionDigits: 2 });
      renderAIProviderRows(summary.providers || []);
      renderAIDailyRows(summary.daily_usage || []);
      renderAIRecentRows(summary.recent_activity || []);
      if (status) {
        status.textContent = 'Showing the last ' + days + ' days. Provider attempts are counted separately, so a fallback can create more than one attempt for a single student request.';
        status.dataset.state = 'success';
      }
    } catch (error) {
      console.error('Clariva owner AI usage overview error:', error);
      if (status) {
        status.textContent = window.clarivaFriendlyError?.(error, 'AI provider monitoring could not be loaded. Verify the owner reporting migration is deployed.') || 'AI provider monitoring could not be loaded.';
        status.dataset.state = 'error';
      }
    } finally {
      if (refresh) refresh.disabled = false;
    }
  }

  function metricDateValue(date) {
    const y=date.getFullYear(),m=String(date.getMonth()+1).padStart(2,'0'),d=String(date.getDate()).padStart(2,'0');
    return y+'-'+m+'-'+d;
  }
  function drawOwnerMetricChart(canvasId, rows, series) {
    const canvas=byId(canvasId); if(!canvas) return;
    const width=Math.max(320,canvas.clientWidth||600),height=canvasId==='owner-metrics-chart'?260:220;
    const ratio=window.devicePixelRatio||1; canvas.width=width*ratio;canvas.height=height*ratio;
    const ctx=canvas.getContext('2d');ctx.scale(ratio,ratio);ctx.clearRect(0,0,width,height);
    const pad={l:34,r:12,t:14,b:30},plotW=width-pad.l-pad.r,plotH=height-pad.t-pad.b;
    const max=Math.max(1,...rows.flatMap(r=>series.map(s=>Number(r[s.key]||0))));
    ctx.font='11px sans-serif';ctx.fillStyle='#6f6655';ctx.strokeStyle='#d9cfbb';ctx.lineWidth=1;
    for(let n=0;n<=4;n++){const y=pad.t+plotH*n/4;ctx.beginPath();ctx.moveTo(pad.l,y);ctx.lineTo(width-pad.r,y);ctx.stroke();ctx.fillText(String(Math.round(max*(4-n)/4)),2,y+4);}
    const colors=['#E8941A','#74654e','#111008'];
    series.forEach((s,si)=>{ctx.beginPath();ctx.strokeStyle=colors[si%colors.length];ctx.lineWidth=2;rows.forEach((r,i)=>{const x=pad.l+(rows.length<=1?plotW/2:i*plotW/(rows.length-1));const y=pad.t+plotH-(Number(r[s.key]||0)/max)*plotH;if(i===0)ctx.moveTo(x,y);else ctx.lineTo(x,y);});ctx.stroke();});
    ctx.fillStyle='#6f6655';[0,Math.floor((rows.length-1)/2),rows.length-1].filter((v,i,a)=>v>=0&&a.indexOf(v)===i).forEach(i=>{const x=pad.l+(rows.length<=1?plotW/2:i*plotW/(rows.length-1));ctx.fillText(String(rows[i]?.day||'').slice(5),Math.max(0,x-17),height-8);});
    ctx.fillStyle='#111008';ctx.fillText(series.map(s=>s.label).join('  •  '),pad.l,pad.t+9);
  }
  async function loadOwnerMetrics() {
    const status=byId('owner-metrics-status'),start=byId('owner-metrics-start')?.value,end=byId('owner-metrics-end')?.value;
    if(!start||!end||end<start){if(status)status.textContent='Choose a valid date range.';return;}
    const days=(Date.parse(end)-Date.parse(start))/86400000;
    if(days>397){if(status)status.textContent='Choose a date range of no more than 13 months.';return;}
    if(status)status.textContent='Loading metrics…';
    try{
      const {data,error}=await supabaseClient.rpc('owner_metrics_daily',{p_start_date:start,p_end_date:end});
      if(error)throw error;
      const rows=Array.isArray(data)?data:[];
      const sum=k=>rows.reduce((n,r)=>n+Number(r[k]||0),0);
      setMetric('owner-metric-signups',sum('signups'));
      setMetric('owner-metric-active',sum('active_users'));
      setMetric('owner-metric-engagements',sum('engagements'));
      setMetric('owner-metric-online',end===metricDateValue(new Date())&&rows.length?rows[rows.length-1].online_users:0);
      drawOwnerMetricChart('owner-metrics-chart',rows,[{key:'signups',label:'Sign-ups'},{key:'active_users',label:'Active users'}]);
      drawOwnerMetricChart('owner-engagement-chart',rows,[{key:'engagements',label:'Engagement events'}]);
      if(status)status.textContent='Showing '+rows.length+' days. Event-based activity is available from the instrumentation release date; presence is a separate signal.';
    }catch(error){console.error('Owner metrics load failed:',error);if(status)status.textContent=window.clarivaFriendlyError?.(error,'Metrics are not available until the database migration is deployed.')||'Metrics are not available yet.';}
  }
  async function loadOwnerUserMetrics() {
    const userId=byId('owner-metrics-user')?.value,start=byId('owner-metrics-start')?.value,end=byId('owner-metrics-end')?.value;
    if(!userId||!start||!end)return;
    try{
      const {data,error}=await supabaseClient.rpc('owner_metrics_user_daily',{p_user_id:userId,p_start_date:start,p_end_date:end});
      if(error)throw error;
      const rows=Array.isArray(data)?data:[];
      setMetric('owner-user-active-days',rows.filter(r=>r.active).length);
      setMetric('owner-user-engagements',rows.reduce((n,r)=>n+Number(r.engagements||0),0));
      drawOwnerMetricChart('owner-user-metrics-chart',rows,[{key:'engagements',label:'Engagements'}]);
    }catch(error){console.error('Owner user metrics load failed:',error);}
  }
  function populateOwnerMetricsUsers() {
    const select=byId('owner-metrics-user');if(!select)return;
    const previous=select.value;select.replaceChildren(new Option('Select a user',''));
    accounts.forEach(a=>select.add(new Option(a.full_name+' · '+a.role,a.user_id)));
    if(accounts.some(a=>a.user_id===previous))select.value=previous;
  }

  async function loadOwnerOverviewActiveUsers() {
    const end=new Date(),start=new Date(end);start.setDate(end.getDate()-6);
    try {
      const {data,error}=await supabaseClient.rpc('owner_metrics_daily',{
        p_start_date:metricDateValue(start),p_end_date:metricDateValue(end)
      });
      if(error)throw error;
      const rows=Array.isArray(data)?data:[];
      setMetric('owner-overview-dau',rows.length?rows[rows.length-1].active_users:0);
      drawOwnerMetricChart('owner-overview-dau-chart',rows,[{key:'active_users',label:'Daily active users'}]);
    } catch(error) {
      console.warn('Daily active-user overview is not available yet:',error);
      const node=byId('owner-overview-dau');if(node)node.textContent='—';
    }
  }

  function initialize() {
    if (!byId('owner-dashboard')) return;
    initializeOwnerSectionNavigation();
    byId('owner-refresh-accounts')?.addEventListener('click', loadAccounts);
    byId('owner-refresh-activity')?.addEventListener('click', loadActivity);
    byId('owner-refresh-extractions')?.addEventListener('click', loadExtractionOverview);
    byId('owner-ai-usage-refresh')?.addEventListener('click', loadAIUsageOverview);
    byId('owner-ai-usage-days')?.addEventListener('change', loadAIUsageOverview);
    byId('owner-metrics-refresh')?.addEventListener('click', loadOwnerMetrics);
    byId('owner-metrics-user')?.addEventListener('change', loadOwnerUserMetrics);
    byId('owner-account-search')?.addEventListener('input', renderAccounts);
    ['owner-filter-verification','owner-filter-activity','owner-filter-level','owner-filter-department']
      .forEach(id => byId(id)?.addEventListener('change', renderAccounts));
    byId('owner-account-back')?.addEventListener('click', showDirectory);
    document.querySelectorAll('[data-owner-filter]').forEach(button => button.addEventListener('click', () => {
      selectedFilter = button.dataset.ownerFilter || 'all';
      document.querySelectorAll('[data-owner-filter]').forEach(item => {
        const active = item === button;
        item.classList.toggle('is-active', active);
        item.setAttribute('aria-pressed', String(active));
      });
      renderAccounts();
    }));
    // Load owner-only data only after the shared route guard confirms access.
    const loadOwnerDashboardData = () => { void loadAccounts(); void loadActivity(); void loadExtractionOverview(); void loadAIUsageOverview(); void loadOwnerOverviewActiveUsers();
      const today=new Date(), start=new Date(today);start.setDate(today.getDate()-29);
      if(byId('owner-metrics-start'))byId('owner-metrics-start').value=metricDateValue(start);
      if(byId('owner-metrics-end'))byId('owner-metrics-end').value=metricDateValue(today);
    };
    const ready = window.clarivaPageReady;
    if (ready && typeof ready.then === 'function') {
      ready.then(loadOwnerDashboardData).catch(error => {
        console.error('Owner dashboard initialization was blocked:', error);
      });
    } else {
      loadOwnerDashboardData();
    }
  }

  initialize();
})();
