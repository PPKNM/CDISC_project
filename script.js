// ── Sticky header shadow on scroll ──────────────────────────
const header = document.getElementById('site-header');
window.addEventListener('scroll', () => {
  header.classList.toggle('scrolled', window.scrollY > 10);
});

// ── Mobile hamburger toggle ──────────────────────────────────
const hamburger = document.getElementById('hamburger');
const mainNav   = document.getElementById('main-nav');

hamburger.addEventListener('click', () => {
  mainNav.classList.toggle('open');
});

// Close nav on link click (mobile)
mainNav.querySelectorAll('a').forEach(link => {
  link.addEventListener('click', () => mainNav.classList.remove('open'));
});

// ── Smooth scroll active nav link highlight ─────────────────
const sections = document.querySelectorAll('section[id], div[id]');
const navLinks  = document.querySelectorAll('.main-nav a[href^="#"]');

const observer = new IntersectionObserver(entries => {
  entries.forEach(entry => {
    if (entry.isIntersecting) {
      navLinks.forEach(link => {
        link.classList.toggle('active', link.getAttribute('href') === `#${entry.target.id}`);
      });
    }
  });
}, { rootMargin: '-40% 0px -55% 0px' });

sections.forEach(sec => observer.observe(sec));

// ── Reveal on scroll ─────────────────────────────────────────
const revealItems = document.querySelectorAll(
  '.track-card, .sim-card, .faculty-card, .cert-card, .collab-card, ' +
  '.pathway-card, .feature-item, .section-header, .two-col-text'
);

revealItems.forEach(el => el.classList.add('reveal'));

const revealObserver = new IntersectionObserver(entries => {
  entries.forEach(entry => {
    if (entry.isIntersecting) {
      entry.target.classList.add('visible');
      revealObserver.unobserve(entry.target);
    }
  });
}, { threshold: 0.1 });

revealItems.forEach(el => revealObserver.observe(el));

// ── Contact form – simple client-side feedback ───────────────
const form = document.getElementById('contact-form');
form.addEventListener('submit', e => {
  e.preventDefault();
  const btn = form.querySelector('button[type="submit"]');
  btn.textContent = 'Message Sent!';
  btn.style.background = 'linear-gradient(135deg, #00a896, #007a6e)';
  btn.disabled = true;
  form.reset();
  setTimeout(() => {
    btn.textContent = 'Send Message';
    btn.style.background = '';
    btn.disabled = false;
  }, 4000);
});

// ── Add active style for nav links ───────────────────────────
const style = document.createElement('style');
style.textContent = `.main-nav a.active { color: var(--primary); font-weight: 600; }`;
document.head.appendChild(style);
