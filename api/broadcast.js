import { Resend } from 'resend';

export default async function handler(req, res) {
  if (req.method !== 'POST') return res.status(405).json({ error: 'Method not allowed' });
  if (!process.env.RESEND_API_KEY) return res.status(200).json({ skipped: true, reason: 'RESEND_API_KEY not configured' });

  const resend = new Resend(process.env.RESEND_API_KEY);
  const { title, message, linkUrl, recipients = [] } = req.body || {};
  const fromAddr = process.env.RESEND_FROM || 'AL AMAL TRAVEL & TOURISM <onboarding@resend.dev>';
  const cleanEmails = [...new Set(recipients.filter(Boolean))];
  if (!cleanEmails.length) return res.status(200).json({ ok: true, sent: 0 });

  try {
    await resend.emails.send({
      from: fromAddr,
      to: ['alamal.officials@gmail.com'],
      bcc: cleanEmails.slice(0, 50),
      subject: title || 'Special Offer from Al Amal Travel & Tourism',
      html: `
        <div style="font-family:sans-serif;max-width:560px;margin:auto;padding:24px;border:1px solid #f59e0b;border-radius:16px;">
          <h2 style="color:#d97706;margin-top:0;">${title}</h2>
          <p style="font-size:15px;line-height:1.6;color:#18181b;">${message}</p>
          ${linkUrl ? `<p><a href="${linkUrl}" style="display:inline-block;padding:10px 18px;background:#f59e0b;color:#09090b;font-weight:700;text-decoration:none;border-radius:10px;">View Offer</a></p>` : ''}
          <hr style="border:none;border-top:1px solid #e5e7eb;margin:20px 0;"/>
          <p style="font-size:12px;color:#71717a;">AL AMAL TRAVEL &amp; TOURISM · Office 42 DB Kud Wala Road, Tahseel Yazman, District Bahawalpur · 0346 8841090</p>
        </div>`
    });
    return res.status(200).json({ ok: true, sent: cleanEmails.length });
  } catch (err) {
    return res.status(500).json({ error: err.message });
  }
}
