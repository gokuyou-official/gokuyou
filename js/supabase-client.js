(function () {
  try {
    var URL = window.GOKUYOU_CONFIG.SUPABASE_URL;
    var KEY = window.GOKUYOU_CONFIG.SUPABASE_KEY;

    window.supabaseClient = supabase.createClient(URL, KEY, {
      auth: {
        persistSession: true,
        autoRefreshToken: true,
        detectSessionInUrl: true,
        flowType: 'implicit',
        storageKey: 'gokuyou-auth'
      }
    });

    window.gAuth = {
      signIn: function (email) {
        return window.supabaseClient.auth.signInWithOtp({
          email: email,
          options: {
            emailRedirectTo: 'https://gokuyou-official.github.io/gokuyou/pages/auth-callback.html'
          }
        });
      },
      signOut: async function () {
        try {
          await window.supabaseClient.auth.signOut();
        } catch (e) {
          console.error(e);
        }
        window.location.href = '/gokuyou/pages/login.html';
      },
      getSession: async function () {
        var result = await window.supabaseClient.auth.getSession();
        return result.data.session;
      }
    };

    // セッション変化を監視してトークン自動更新
    window.supabaseClient.auth.onAuthStateChange(function (event, session) {
      if (event === 'SIGNED_OUT') {
        var currentPath = window.location.pathname;
        var protectedPaths = ['/gokuyou/pages/profile.html'];
        if (protectedPaths.indexOf(currentPath) !== -1) {
          window.location.href = '/gokuyou/pages/login.html';
        }
      }
    });

    document.addEventListener('DOMContentLoaded', function () {
      try {
        window.supabaseClient.auth.getSession().then(function (result) {
          var session = result && result.data ? result.data.session : null;

          // 管理者フラグ設定（GA4フィルター用）
          if (session && session.user && session.user.email && window.crypto && crypto.subtle) {
            crypto.subtle.digest('SHA-256', new TextEncoder().encode('gokuyou-owner:' + session.user.email.trim().toLowerCase())).then(function (buf) {
              var hex = Array.from(new Uint8Array(buf)).map(function (b) { return b.toString(16).padStart(2, '0'); }).join('');
              if (hex === 'e527cbbc92752d0b950b84bfa6f62b5e71ef8646cb42de185e16e6c0e1ad0204') { localStorage.setItem('gokuyou-admin', '1'); }
            }).catch(function () {});
          }

          // サイドバーのナビリンク（navLinkは<a>要素のため入れ子にならないよう直接設定）
          var navLink = document.getElementById('nav-auth-link');
          if (navLink) {
            if (session) {
              navLink.href = '/gokuyou/pages/profile.html';
              navLink.textContent = 'マイページ';
            } else {
              navLink.href = '/gokuyou/pages/login.html';
              navLink.textContent = 'ログイン';
            }
          }

          // ヒーローセクションの認証リンク（index.html）
          var heroLink = document.getElementById('hero-auth-link');
          if (heroLink) {
            if (session) {
              heroLink.href = '/gokuyou/pages/profile.html';
              heroLink.textContent = '👤 マイページ';
            } else {
              heroLink.href = '/gokuyou/pages/login.html';
              heroLink.textContent = '👤 ログイン / マイページ';
            }
          }
        }).catch(function (e) {
          console.error(e);
        });
      } catch (e) {
        console.error(e);
      }
    });
  } catch (e) {
    console.error(e);
  }
})();
