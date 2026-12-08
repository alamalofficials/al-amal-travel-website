const { Resend } = require('resend');

const ADMIN_EMAIL = 'alamal.officials@gmail.com';
const DEFAULT_FROM_EMAIL = 'AL AMAL TRAVEL & TOURISM <onboarding@resend.dev>';

function escapeHtml(value) {
  return String(value ?? '')
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;');
}

function isValidEmail(email) {
  return typeof email === 'string' && /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email.trim());
}

module.exports = async function handler(req, res) {
  if (req.method === 'OPTIONS') {
    res.setHeader('Allow', 'POST, OPTIONS');
    return res.status(204).end();
  }

  if (req.method !== 'POST') {
    res.setHeader('Allow', 'POST, OPTIONS');
    return res.status(405).json({ ok: false, error: 'Method not allowed' });
  }

  const apiKey = process.env.RESEND_API_KEY;
  if (!apiKey) {
    return res.status(500).json({ ok: false, error: 'RESEND_API_KEY is not configured' });
  }

  let body = req.body;
  if (typeof body === 'string') {
    try {
      body = JSON.parse(body);
    } catch {
      return res.status(400).json({ ok: false, error: 'Invalid JSON payload' });
    }
  }
  body = body || {};

  const ref = String(body.ref || '').trim();
  const name = String(body.name || '').trim();
  const phone = String(body.phone || '').trim();
  const city = String(body.city || 'Not specified').trim();
  const item = String(body.item || 'Travel Enquiry').trim();
  const subtitle = String(body.subtitle || '').trim();
  const notes = String(body.notes || 'None').trim();
  const customerEmail = String(body.email || '').trim();

  if (!ref || !name || !phone) {
    return res.status(400).json({
      ok: false,
      error: 'Missing required fields: ref, name, and phone are required'
    });
  }

  const resend = new Resend(apiKey);
  const fromEmail = process.env.RESEND_FROM_EMAIL || DEFAULT_FROM_EMAIL;

  const adminHtml = `
    <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto; border: 1px solid #e4e4e7; border-radius: 12px; overflow: hidden;">
      <div style="background: #09090b; color: #f59e0b; padding: 20px 24px;">
        <h2 style="margin: 0; font-size: 18px;">New Booking / Enquiry — AL AMAL TRAVEL &amp; TOURISM</h2>
        <p style="margin: 6px 0 0; color: #e4e4e7; font-size: 13px;">Reference: <strong>${escapeHtml(ref)}</strong></p>
      </div>
      <div style="padding: 20px 24px; color: #18181b; font-size: 14px; line-height: 1.6;">
        <table style="width: 100%; border-collapse: collapse;">
          <tr><td style="padding: 6px 0; color: #71717a; width: 150px;">Booking Ref</td><td style="padding: 6px 0;"><strong>${escapeHtml(ref)}</strong></td></tr>
          <tr><td style="padding: 6px 0; color: #71717a;">Package / Visa</td><td style="padding: 6px 0;"><strong>${escapeHtml(item)}</strong>${subtitle ? `<br><span style="color:#52525b;font-size:12px;">${escapeHtml(subtitle)}</span>` : ''}</td></tr>
          <tr><td style="padding: 6px 0; color: #71717a;">Customer Name</td><td style="padding: 6px 0;">${escapeHtml(name)}</td></tr>
          <tr><td style="padding: 6px 0; color: #71717a;">Phone / WhatsApp</td><td style="padding: 6px 0;">${escapeHtml(phone)}</td></tr>
          <tr><td style="padding: 6px 0; color: #71717a;">City</td><td style="padding: 6px 0;">${escapeHtml(city)}</td></tr>
          ${customerEmail ? `<tr><td style="padding: 6px 0; color: #71717a;">Customer Email</td><td style="padding: 6px 0;">${escapeHtml(customerEmail)}</td></tr>` : ''}
          <tr><td style="padding: 6px 0; color: #71717a; vertical-align: top;">Notes / Dates</td><td style="padding: 6px 0;">${escapeHtml(notes)}</td></tr>
        </table>
      </div>
    </div>
  `;

  try {
    const adminResult = await resend.emails.send({
      from: fromEmail,
      to: [ADMIN_EMAIL],
      subject: `[${ref}] New Enquiry: ${item} — ${name}`,
      html: adminHtml,
      ...(isValidEmail(customerEmail) ? { replyTo: customerEmail } : {})
    });

    if (adminResult.error) {
      return res.status(502).json({
        ok: false,
        error: adminResult.error.message || 'Failed to send admin notification email'
      });
    }

    let customerEmailSent = false;
    let customerEmailId = null;
    let customerEmailWarning = null;

    if (isValidEmail(customerEmail)) {
      const customerHtml = `
        <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto; border: 1px solid #e4e4e7; border-radius: 12px; overflow: hidden;">
          <div style="background: #09090b; color: #f59e0b; padding: 20px 24px;">
            <h2 style="margin: 0; font-size: 18px;">AL AMAL TRAVEL &amp; TOURISM</h2>
            <p style="margin: 6px 0 0; color: #e4e4e7; font-size: 13px;">Booking / Enquiry Confirmation</p>
          </div>
          <div style="padding: 20px 24px; color: #18181b; font-size: 14px; line-height: 1.6;">
            <p>Assalam o Alaikum <strong>${escapeHtml(name)}</strong>,</p>
            <p>Thank you for contacting <strong>AL AMAL TRAVEL &amp; TOURISM</strong>. We have received your request and assigned a travel advisor.</p>
            <div style="background: #fffbeb; border: 1px solid #fde68a; border-radius: 10px; padding: 14px 16px; margin: 16px 0;">
              <div><strong>Reference ID:</strong> ${escapeHtml(ref)}</div>
              <div><strong>Selected Service:</strong> ${escapeHtml(item)}</div>
              ${subtitle ? `<div style="font-size: 12px; color: #52525b; margin-top: 2px;">${escapeHtml(subtitle)}</div>` : ''}
              <div><strong>City:</strong> ${escapeHtml(city)}</div>
              <div><strong>Notes:</strong> ${escapeHtml(notes)}</div>
            </div>
            <p style="font-size: 13px; color: #52525b;">
              You can track your status anytime using Reference ID <strong>${escapeHtml(ref)}</strong>.<br>
              Office 42 DB Kud Wala Road, Tahseel Yazman, District Bahawalpur<br>
              Phone / WhatsApp: 0346 8841090 · 0320 1869635 · alamal.officials@gmail.com
            </p>
          </div>
        </div>
      `;

      const customerResult = await resend.emails.send({
        from: fromEmail,
        to: [customerEmail],
        subject: `Request Confirmed (${ref}) — AL AMAL TRAVEL & TOURISM`,
        html: customerHtml,
        replyTo: ADMIN_EMAIL
      });

      if (customerResult.error) {
        customerEmailWarning = customerResult.error.message;
      } else {
        customerEmailSent = true;
        customerEmailId = customerResult.data ? customerResult.data.id : null;
      }
    }

    return res.status(200).json({
      ok: true,
      ref,
      adminEmailId: adminResult.data ? adminResult.data.id : null,
      customerEmailSent,
      customerEmailId,
      ...(customerEmailWarning ? { customerEmailWarning } : {})
    });
  } catch (err) {
    return res.status(500).json({
      ok: false,
      error: err && err.message ? err.message : 'Unexpected email error'
    });
  }
};
