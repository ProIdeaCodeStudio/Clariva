// Shared Clariva account menu: profile details, saved avatar, and dashboard switching.
(() => {
  'use strict';

  const avatars = {
    'avatar-1': '🎓',
    'avatar-2': '📚',
    'avatar-3': '💡',
    'avatar-4': '⚛️',
    'avatar-5': '🌿'
  };

  const byId = id => document.getElementById(id);
  const page = window.location.pathname.split('/').pop();
  const isAdminPage = page === 'AdminDashboard.html';
  const isOwnerPage = page === 'OwnerDashboard.html';
  const isStudentPage = page === 'Undergraduates.html';

  function setStatus(message, state = 'info') {
    const status = byId('clariva-profile-status');
    if (!status) return;
    status.textContent = message;
    status.dataset.state = state;
  }

  function setAvatar(choice) {
    const safeChoice = Object.prototype.hasOwnProperty.call(avatars, choice) ? choice : 'avatar-1';
    const avatar = byId('clariva-current-avatar');
    if (avatar) {
      avatar.textContent = avatars[safeChoice];
      avatar.dataset.avatar = safeChoice;
    }
    document.querySelectorAll('[data-avatar-choice]').forEach(button => {
      button.setAttribute('aria-pressed', String(button.dataset.avatarChoice === safeChoice));
    });
  }


  function academicMonthOptions(selected) {
    const names = ['January','February','March','April','May','June','July','August','September','October','November','December'];
    return '<option value="">Select month</option>' + names.map((name, index) =>
      '<option value="' + (index + 1) + '"' + (Number(selected) === index + 1 ? ' selected' : '') + '>' + name + '</option>'
    ).join('');
  }

  function academicYearOptions(selected) {
    const currentYear = new Date().getFullYear();
    const years = Array.from({ length: currentYear - 1999 + 11 }, (_, index) => 2000 + index);
    return '<option value="">Select year</option>' + years.map(year =>
      '<option value="' + year + '"' + (Number(selected) === year ? ' selected' : '') + '>' + year + '</option>'
    ).join('');
  }

  function openAcademicDetailsEditor(user, profile) {
    if (!user || !profile || !supabaseClient) return;
    if (window.clarivaOfflineMode === true) return;

    let dialog = byId('clariva-academic-details-dialog');
    if (!dialog) {
      dialog = document.createElement('dialog');
      dialog.id = 'clariva-academic-details-dialog';
      dialog.className = 'clariva-academic-dialog';
      dialog.setAttribute('aria-labelledby', 'clariva-academic-details-title');
      dialog.innerHTML = `
        <form id="clariva-academic-details-form">
          <div class="clariva-academic-dialog-header">
            <div>
              <p class="features-label">Account information</p>
              <h2 id="clariva-academic-details-title">My Academic Details</h2>
            </div>
            <button class="clariva-academic-dialog-close" type="button" data-academic-close aria-label="Close">×</button>
          </div>
          <p class="clariva-academic-dialog-copy">Keep your academic level and timeline accurate so Clariva can show the right learning resources.</p>
          <div class="clariva-academic-dialog-fields">
            <label for="clariva-edit-level">Current academic level
              <select id="clariva-edit-level" required>
                <option value="100">100 Level</option><option value="200">200 Level</option>
                <option value="300">300 Level</option><option value="400">400 Level</option>
                <option value="500">500 Level</option>
              </select>
            </label>
            <label for="clariva-edit-start-month">Started — month
              <select id="clariva-edit-start-month" required>${academicMonthOptions()}</select>
            </label>
            <label for="clariva-edit-start-year">Started — year
              <select id="clariva-edit-start-year" required>${academicYearOptions()}</select>
            </label>
            <label for="clariva-edit-end-month">Expected completion — month
              <select id="clariva-edit-end-month" required>${academicMonthOptions()}</select>
            </label>
            <label for="clariva-edit-end-year">Expected completion — year
              <select id="clariva-edit-end-year" required>${academicYearOptions()}</select>
            </label>
          </div>
          <p class="clariva-academic-dialog-warning">If you change your academic level, Clariva will reset the previous confirmation and timeline. Any current or scheduled course-representative appointment will also be revoked and must be renewed by an administrator.</p>
          <p id="clariva-academic-details-status" class="clariva-academic-dialog-status" role="status" aria-live="polite"></p>
          <div class="clariva-academic-dialog-actions">
            <button class="clariva-academic-dialog-cancel" type="button" data-academic-close>Cancel</button>
            <button class="clariva-academic-dialog-save" type="submit">Save academic details</button>
          </div>
        </form>`;
      document.body.appendChild(dialog);
      dialog.querySelectorAll('[data-academic-close]').forEach(button => {
        button.addEventListener('click', () => dialog.close());
      });
    }

    const form = byId('clariva-academic-details-form');
    const level = byId('clariva-edit-level');
    const startMonth = byId('clariva-edit-start-month');
    const startYear = byId('clariva-edit-start-year');
    const endMonth = byId('clariva-edit-end-month');
    const endYear = byId('clariva-edit-end-year');
    const status = byId('clariva-academic-details-status');
    const save = dialog.querySelector('[type="submit"]');

    level.value = String(profile.Level || '100');
    startMonth.innerHTML = academicMonthOptions(profile.academic_level_started_month);
    startYear.innerHTML = academicYearOptions(profile.academic_level_started_year);
    endMonth.innerHTML = academicMonthOptions(profile.expected_level_completion_month);
    endYear.innerHTML = academicYearOptions(profile.expected_level_completion_year);
    status.textContent = '';
    save.disabled = false;

    form.onsubmit = async event => {
      event.preventDefault();
      const values = {
        p_level: level.value,
        p_start_month: Number(startMonth.value),
        p_start_year: Number(startYear.value),
        p_expected_completion_month: Number(endMonth.value),
        p_expected_completion_year: Number(endYear.value)
      };
      if (Object.values(values).some(value => value === '' || !Number.isFinite(Number(value)) || Number(value) <= 0)) {
        status.textContent = 'Complete all academic details before saving.';
        return;
      }
      if (values.p_start_year * 12 + values.p_start_month > values.p_expected_completion_year * 12 + values.p_expected_completion_month) {
        status.textContent = 'Expected completion cannot be earlier than the level start date.';
        return;
      }
      const levelChanged = String(profile.Level || '') !== values.p_level;
      if (levelChanged && String(profile.Role || '').toLowerCase() === 'student' && window.clarivaIsCourseRep === true) {
        const confirmed = window.confirm('Changing your academic level will revoke your current or scheduled course-representative appointments. An administrator will need to appoint you again. Continue?');
        if (!confirmed) return;
      }
      save.disabled = true;
      status.textContent = 'Saving your academic details…';
      if (!navigator.onLine) {
        status.textContent = 'Reconnect to the internet before saving your academic details.';
        save.disabled = false;
        return;
      }
      try {
        const { error } = await supabaseClient.rpc('update_my_academic_details', values);
        if (error) throw error;
        setStatus('Academic details updated. Refreshing your workspace…', 'success');
        dialog.close();
        window.location.reload();
      } catch (error) {
        console.error('Clariva academic details update failed:', error);
        status.textContent = window.clarivaFriendlyError?.(error, error.message || 'Your academic details could not be saved. Try again.') || error.message || 'Your academic details could not be saved. Try again.';
        save.disabled = false;
      }
    };

    if (typeof dialog.showModal === 'function') dialog.showModal();
    else setStatus('This browser does not support the academic details editor. Please update your browser.', 'error');
  }

  function requireDepartmentDetails(user, profile) {
    if (!user?.id || !profile || window.clarivaOfflineMode === true) return;
    if (String(profile.department || '').trim()) return;

    let dialog = byId('clariva-required-department-dialog');
    if (!dialog) {
      dialog = document.createElement('dialog');
      dialog.id = 'clariva-required-department-dialog';
      dialog.setAttribute('aria-labelledby', 'clariva-required-department-title');
      dialog.style.cssText = 'width:min(480px,calc(100% - 32px));max-width:480px;padding:0;border:1px solid #d8c9a8;border-radius:16px;background:#fffaf0;color:#241d12;box-shadow:0 20px 70px rgba(0,0,0,.28)';
      dialog.innerHTML = `
        <form id="clariva-required-department-form" style="padding:26px;display:grid;gap:16px">
          <p style="margin:0;color:#8a5b1d;font-size:12px;letter-spacing:1.4px;text-transform:uppercase">Required account information</p>
          <h2 id="clariva-required-department-title" style="margin:0;font-size:24px;line-height:1.2">Confirm your department</h2>
          <p style="margin:0;line-height:1.55">Clariva is updating its academic profiles. Please enter your department to continue using your account. This is a one-time requirement.</p>
          <label for="clariva-required-department-input" style="display:grid;gap:7px;font-weight:600">Department
            <input id="clariva-required-department-input" type="text" minlength="2" maxlength="120" autocomplete="organization-title" required placeholder="e.g. Electrical/Electronics Engineering" style="box-sizing:border-box;width:100%;min-height:46px;padding:11px 12px;border:1px solid #c8b99a;border-radius:8px;background:#fff;color:#241d12;font:inherit">
          </label>
          <p id="clariva-required-department-status" role="status" aria-live="polite" style="margin:0;min-height:20px;color:#8a4b16;font-size:13px"></p>
          <button type="submit" style="min-height:46px;border:0;border-radius:8px;background:#e8941a;color:#111008;font-weight:700;font:inherit;cursor:pointer">Save department and continue</button>
        </form>`;
      document.body.appendChild(dialog);
      dialog.addEventListener('cancel', event => event.preventDefault());
      dialog.addEventListener('click', event => {
        if (event.target === dialog) event.preventDefault();
      });
    }

    const form = byId('clariva-required-department-form');
    const input = byId('clariva-required-department-input');
    const status = byId('clariva-required-department-status');
    const save = form.querySelector('[type="submit"]');
    if (dialog.open) return;

    form.onsubmit = async event => {
      event.preventDefault();
      const department = input.value.trim();
      if (department.length < 2 || department.length > 120) {
        status.textContent = 'Enter a department name between 2 and 120 characters.';
        return;
      }
      if (!navigator.onLine) {
        status.textContent = 'Reconnect to the internet to save this required information.';
        return;
      }
      save.disabled = true;
      status.textContent = 'Saving your department…';
      try {
        const { error } = await supabaseClient.rpc('update_my_department', { p_department: department });
        if (error) throw error;
        if (window.clarivaCachedProfile) window.clarivaCachedProfile.department = department;
        status.textContent = 'Department saved. Loading your workspace…';
        window.location.reload();
      } catch (error) {
        console.error('Clariva required department update failed:', error);
        status.textContent = window.clarivaFriendlyError?.(error, error.message || 'Your department could not be saved. Try again.') || error.message || 'Your department could not be saved. Try again.';
        save.disabled = false;
      }
    };

    if (typeof dialog.showModal === 'function') dialog.showModal();
    else {
      status.textContent = 'This browser cannot open the required profile form. Please update your browser.';
      dialog.setAttribute('open', '');
    }
  }

  function constrainMenuToViewport(menu, toggle) {
    if (!menu || !toggle) return;
    const anchor = toggle.getBoundingClientRect();
    const viewportHeight = window.visualViewport?.height || document.documentElement.clientHeight || window.innerHeight;
    const availableHeight = Math.max(120, Math.floor(viewportHeight - anchor.bottom - 20));

    // Keep the dropdown anchored to its header-actions container. Fixed
    // positioning can use a transformed ancestor as its containing block,
    // which offsets the menu horizontally on some mobile/split-screen layouts.
    menu.style.position = 'absolute';
    menu.style.top = 'calc(100% + 12px)';
    menu.style.right = '0';
    menu.style.left = 'auto';
    menu.style.bottom = 'auto';
    menu.style.maxHeight = availableHeight + 'px';
    menu.style.overflowX = 'hidden';
    menu.style.overflowY = 'auto';
    menu.style.overscrollBehaviorY = 'contain';
    menu.style.webkitOverflowScrolling = 'touch';
  }

  function refreshOpenMenuPositions() {
    const nav = byId('clariva-nav-menu');
    const profile = byId('clariva-profile-menu');
    if (nav && !nav.hidden) constrainMenuToViewport(nav, byId('clariva-menu-toggle'));
    if (profile && !profile.hidden) constrainMenuToViewport(profile, byId('clariva-profile-toggle'));
  }

  function closeMenus() {
    const nav = byId('clariva-nav-menu');
    const profile = byId('clariva-profile-menu');
    const navToggle = byId('clariva-menu-toggle');
    const profileToggle = byId('clariva-profile-toggle');
    if (nav) nav.hidden = true;
    if (profile) profile.hidden = true;
    navToggle?.setAttribute('aria-expanded', 'false');
    profileToggle?.setAttribute('aria-expanded', 'false');
  }

  async function initialize() {
    if (!byId('clariva-profile-toggle')) return;
    if (window.clarivaOfflineMode === true) {
      const academicLink = byId('clariva-academic-details-link');
      if (academicLink) academicLink.hidden = true;
      const cached = window.clarivaCachedProfile || {};
      const user = window.clarivaOfflineUser || {};
      const role = String(cached.Role || '').toLowerCase();
      if (byId('clariva-profile-name')) byId('clariva-profile-name').textContent = cached.Name || 'Clariva member';
      if (byId('clariva-profile-email')) byId('clariva-profile-email').textContent = user.email || 'Offline account';
      if (byId('clariva-profile-role')) byId('clariva-profile-role').textContent = role ? role.charAt(0).toUpperCase() + role.slice(1) : 'Member';
      if (byId('clariva-profile-level')) byId('clariva-profile-level').textContent = cached.Level ? 'Level ' + cached.Level : 'Offline access';
      document.querySelectorAll('[data-avatar-choice]').forEach(button => { button.disabled = true; });
      const toggle = byId('clariva-menu-toggle');
      toggle?.addEventListener('click', () => {
        const nav = byId('clariva-nav-menu');
        const open = nav.hidden;
        nav.hidden = !open;
        if (open) constrainMenuToViewport(nav, toggle);
        toggle.setAttribute('aria-expanded', String(open));
      });
      if (byId('clariva-sign-out')) byId('clariva-sign-out').hidden = true;
      if (byId('clariva-profile-toggle')) byId('clariva-profile-toggle').hidden = true;
      return;
    }
    if (typeof supabaseClient === 'undefined' || !supabaseClient) return;

    const { data: { user }, error: authError } = await supabaseClient.auth.getUser();
    if (authError || !user) return;

    const { data: profile, error } = await supabaseClient
      .from('students')
      .select('Name, Role, Level, department, avatar_choice, academic_level_confirmed_at, academic_level_started_month, academic_level_started_year, expected_level_completion_month, expected_level_completion_year')
      .eq('user_id', user.id)
      .single();

    const academicLink = byId('clariva-academic-details-link');
    if (academicLink) academicLink.hidden = !profile;

    if (error || !profile) {
      setStatus(window.clarivaFriendlyError?.(error, 'Unable to load account details. Refresh and try again.') || 'Unable to load account details. Refresh and try again.', 'error');
    }

    if (profile && !error) requireDepartmentDetails(user, profile);

    const role = String(profile?.Role || '').toLowerCase();
    const isPrivileged = ['admin', 'owner'].includes(role);
    const name = profile?.Name || 'Clariva member';

    const nameNode = byId('clariva-profile-name');
    const emailNode = byId('clariva-profile-email');
    const roleNode = byId('clariva-profile-role');
    const levelNode = byId('clariva-profile-level');
    if (nameNode) nameNode.textContent = name;
    if (emailNode) emailNode.textContent = user.email || 'Email unavailable';
    if (roleNode) roleNode.textContent = role ? role.charAt(0).toUpperCase() + role.slice(1) : 'Member';
    if (levelNode) levelNode.textContent = profile?.Level ? 'Level ' + profile.Level : '—';

    const courseRepLink = byId('clariva-course-rep-dashboard-link');
    if (courseRepLink) {
      courseRepLink.href = 'AdminDashboard.html?courseRep=1';
      courseRepLink.hidden = !(window.clarivaHasCourseRepAppointment === true && (isStudentPage || isOwnerPage || isAdminPage));
    }

    const studentLink = byId('clariva-student-dashboard-link');
    const adminLink = byId('clariva-admin-dashboard-link');
    const ownerLink = byId('clariva-owner-dashboard-link');
    if (studentLink) studentLink.hidden = !isPrivileged || isStudentPage;
    if (adminLink) adminLink.hidden = !isPrivileged || isAdminPage;
    if (ownerLink) ownerLink.hidden = role !== 'owner' || isOwnerPage;

    setAvatar(profile?.avatar_choice);

    byId('clariva-academic-details-link')?.addEventListener('click', event => {
      event.preventDefault();
      closeMenus();
      openAcademicDetailsEditor(user, profile);
    });

    byId('clariva-menu-toggle')?.addEventListener('click', () => {
      const nav = byId('clariva-nav-menu');
      const open = nav.hidden;
      closeMenus();
      nav.hidden = !open;
      if (open) constrainMenuToViewport(nav, byId('clariva-menu-toggle'));
      byId('clariva-menu-toggle').setAttribute('aria-expanded', String(open));
    });

    byId('clariva-profile-toggle')?.addEventListener('click', () => {
      const menu = byId('clariva-profile-menu');
      const open = menu.hidden;
      closeMenus();
      menu.hidden = !open;
      if (open) constrainMenuToViewport(menu, byId('clariva-profile-toggle'));
      byId('clariva-profile-toggle').setAttribute('aria-expanded', String(open));
    });

    document.querySelectorAll('[data-avatar-choice]').forEach(button => {
      button.addEventListener('click', async () => {
        const choice = button.dataset.avatarChoice;
        if (!avatars[choice] || button.disabled) return;
        button.disabled = true;
        setStatus('Saving your avatar…');
        const { error: updateError } = await supabaseClient
          .from('students')
          .update({ avatar_choice: choice })
          .eq('user_id', user.id);
        button.disabled = false;
        if (updateError) {
          console.error('Avatar preference update failed:', updateError);
          setStatus(window.clarivaFriendlyError?.(updateError, 'Could not save this avatar. Try again.') || 'Could not save this avatar. Try again.', 'error');
          return;
        }
        setAvatar(choice);
        setStatus('Avatar saved to your account.', 'success');
      });
    });

    byId('clariva-sign-out')?.addEventListener('click', async () => {
      const button = byId('clariva-sign-out');
      button.disabled = true;
      button.textContent = 'Signing out…';
      await window.clarivaPrepareForSignOut?.();
      const { error: signOutError } = await supabaseClient.auth.signOut();
      if (signOutError) {
        button.disabled = false;
        button.textContent = 'Sign out';
        setStatus(window.clarivaFriendlyError?.(signOutError, 'Sign-out failed. Try again.') || 'Sign-out failed. Try again.', 'error');
        return;
      }
      window.location.replace('index.html#step-1');
    });

    document.querySelectorAll('#clariva-nav-menu a, #clariva-profile-menu a').forEach(link => {
      link.addEventListener('click', closeMenus);
    });

    document.addEventListener('click', event => {
      if (!event.target.closest('.clariva-header-actions')) closeMenus();
    });
    document.addEventListener('keydown', event => {
      if (event.key === 'Escape') closeMenus();
    });
  }

  window.addEventListener('resize', refreshOpenMenuPositions, { passive: true });
  window.addEventListener('orientationchange', refreshOpenMenuPositions, { passive: true });

  window.initializeClarivaProfileMenu = initialize;

  // ProfileMenu.js is deferred after script.js. Wait for the shared auth guard
  // to finish, then initialize this menu independently of DOMContentLoaded.
  const ready = window.clarivaPageReady;
  if (ready && typeof ready.then === 'function') {
    ready.then(() => initialize()).catch(error => {
      console.error('Clariva profile menu initialization failed:', error);
    });
  } else {
    void initialize();
  }
})();
