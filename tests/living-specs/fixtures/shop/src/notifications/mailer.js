export function createMailer({ now }) {
  const sent = [];
  return {
    sent,
    send(to, { subject, body }) {
      sent.push({ to, subject, body, at: now() });
    },
  };
}
