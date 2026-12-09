import { Resend } from 'resend';

export default async function handler(req, res) {
  if (req.method !== 'POST') return res.status(405).json({ error: 'Method not allowed' });
  if (!process.env.RESEND_API_KEY) return res.status(200).json({ skipped: true, reason: 'RESEND_API_KEY not configured' });

  const resend = new Resend(process.env.RESEND_API_KEY);
  const { type = 'booking', ref, item, name, phone, email, city, notes, status } = req.body || {};
  const fromAddr = process.env.RESEND_FROM || 'AL AMAL TRAVEL & TOURISM <onboarding@resend.dev>';

  try {
    await resend.emails.send({
      from: fromAddr,
      to: ['alamal.officials@gmail.com'],
      subject: type === 'status_update'
        ? `Status Updated (${ref}): ${status}`
        : `New Travel Enquiry (${ref}): ${item}`,
      html: `
        <div style="font-family:sans-serif;max-width:560px;margin:auto;padding:20px;border:1px solid #e5e7eb;border-radius:12px;">
          <h2 style="color:#d97706;margin-top:0;">AL AMAL TRAVEL &amp; TOURISM</h2>
          <p><strong>Reference:</strong> ${ref || '-'}</p>
          <p><strong>Service / Package:</strong> ${item || '-'}</p>
          <p><strong>Customer:</strong> ${name || '-'} (${phone || '-'})</p>
          <p><strong>City:</strong> ${city || '-'}</p>
          <p><strong>Status:</strong> ${status || 'Received'}</p>
          <p><strong>Notes:</strong> ${notes || 'None'}</p>
        </div>`
    });

    if (email) {
      await resend.emails.send({
        from: fromAddr,
        to: [email],
        subject: `Al Amal Travel — ${type === 'status_update' ? 'Booking Update' : 'Enquiry Received'} (${ref})`,
        html: `
          <div style="font-family:sans-serif;max-width:560px;margin:auto;padding:20px;border:1px solid #e5e7eb;border-radius:12px;">
            <h2 style="color:#d97706;margin-top:0;">Assalam o Alaikum ${name || 'Traveler'},</h2>
            <p>Your request for <strong>${item}</strong> has been updated.</p>
            <p><strong>Reference:</strong> ${ref}<br/><strong>Current Status:</strong> ${status || 'Received · Advisor Assigned'}</p>
            <p style="font-size:13px;color:#52525b;">Office 42 DB Kud Wala Road, Tahseel Yazman, District Bahawalpur<br/>Phone / WhatsApp: 0346 8841090, 0320 1869635</p>
          </div>`
      });
    }
    return res.status(200).json({ ok: true });
  } catch (err) {
    return res.status(500).json({ error: err.message });
  }
}
