-- ─────────────────────────────────────────────────────────────────
-- VastuSetu — FAQ seed data
-- 10 starter entries covering core user journeys.
-- ─────────────────────────────────────────────────────────────────

USE vs_customer;

INSERT IGNORE INTO VSFAQTbl
    (category, question, answer, keywords, display_order, locale, is_active)
VALUES
('REGISTRATION',
 'How do I register on VastuSetu?',
 'Open vastusetu.com or the VastuSetu mobile app and tap "Sign Up". Enter your email or phone number, verify the OTP we send you, set a password, and you are in. Buyers can browse immediately. Sellers and agents must complete KYC before publishing listings.',
 'register, sign up, account creation, new user, signup, registration',
 1, 'en', 1),

('KYC',
 'How does KYC verification work for sellers?',
 'After registration, go to Profile > KYC and upload an ID proof (Aadhaar/PAN/Passport), an address proof, and a selfie. We use APISetu APIs to validate identity in real time. Most KYC checks complete within minutes; complex cases are sent for manual review (up to 24 hours). You will receive a notification once verified.',
 'kyc, verification, identity, aadhaar, pan, document upload, seller verification',
 2, 'en', 1),

('RERA',
 'What does the RERA verified badge mean?',
 'RERA (Real Estate Regulation and Development Act, 2016) requires builders to register projects above 500 sqm or 8 units. A "RERA Verified" badge means we have queried the relevant state RERA portal (e.g., MahaRERA, K-RERA) via SurePass.io and confirmed the project is registered, the registration number matches, and the registration is current. Always cross-check the RERA registration number on the official state portal before paying any token amount.',
 'rera, verification, compliance, registration, builder, real estate regulation',
 3, 'en', 1),

('PAYMENT',
 'How do I get a refund for a payment?',
 'Open Profile > Payment History, find the transaction, and tap "Request Refund". Provide a reason and any evidence. Refunds are reviewed by our team within 2 business days. Approved refunds are processed via Razorpay back to the original payment method and typically reflect within 5-7 business days, depending on your bank or UPI provider.',
 'refund, payment, money back, razorpay, transaction reversal, billing issue',
 4, 'en', 1),

('GENERAL',
 'How do I contact customer support?',
 'You have three options: (1) Tap the chat icon in the app or website footer for our 24x7 AI assistant — it can resolve most queries instantly. (2) If the bot cannot help, ask to "talk to a human" and a support agent will join the same chat. (3) Email support@vastusetu.com or call our helpline at +91-80-XXXX-XXXX (Mon-Sat, 9 AM to 8 PM IST). Each contact creates a ticket you can track in Profile > Support Tickets.',
 'contact, support, help, customer service, chat, helpline, agent',
 5, 'en', 1),

('PROPERTY_LISTING',
 'How do I list my property for sale or rent?',
 'You must be a verified seller (complete KYC first). Then tap "Sell" > "Create Listing", fill in the property address, price, photos, description, and RERA registration number (if applicable). Our system runs duplicate detection, geocodes the address, fetches nearby amenities via Google Maps, and queries RERA. Most listings go live within an hour after seller submission.',
 'list property, sell, listing, create listing, post property, seller, advertise',
 6, 'en', 1),

('PROPERTY_SEARCH',
 'How do I use search filters effectively?',
 'On the Search Results page, use the filter sidebar to narrow by city, locality, price range, bedroom count, property type (apartment/villa/plot), furnishing, age of property, and amenities. You can save any filter combination as a "Saved Search" to receive email or push alerts when matching properties are listed. Map view lets you draw a polygon to search a specific area.',
 'search, filter, find property, saved search, alerts, faceted search, map view',
 7, 'en', 1),

('SUBSCRIPTION',
 'What are the subscription tiers and what do they include?',
 'VastuSetu has three tiers. Buyer Free is free forever and lets you search, save listings, and contact sellers (with daily limits). Seller Premium is for individual sellers and unlocks unlimited listings, photo uploads, lead management, and basic analytics. Pro Agent is for agents and brokerages — it adds bulk listing import, branded profile pages, sponsored listings credits, and priority support. Compare features and upgrade any time at vastusetu.com/pricing.',
 'subscription, pricing, plans, tier, premium, pro, free, upgrade, billing',
 8, 'en', 1),

('SECURITY',
 'How does VastuSetu protect my account from fraud?',
 'We run a 5-component risk score on every login: device fingerprint, location anomaly, time-of-access, behaviour baseline, and IP reputation. Logins that score above 70 (out of 100) trigger an OTP verification. We never store your password in plaintext; passwords use BCrypt hashing. You can review active sessions and remotely log out other devices in Profile > Security > Devices. If you spot anything suspicious, change your password and contact support immediately.',
 'security, fraud, risk score, mfa, otp, login, account safety, password',
 9, 'en', 1),

('PRIVACY',
 'How does VastuSetu handle my personal data?',
 'We comply with the Digital Personal Data Protection (DPDP) Act, 2023. Your phone and email are stored in indexed plaintext for login but masked in logs. Highly sensitive fields (PAN, GST, bank account) are encrypted at rest with AES-256-GCM. Aadhaar numbers are never stored — only a verified flag and last 4 digits for display. KYC documents are stored on S3 with server-side encryption. You can request data export, correction, or deletion any time from Profile > Privacy & Data.',
 'privacy, dpdp, data protection, personal information, aadhaar, encryption, gdpr',
 10, 'en', 1);
