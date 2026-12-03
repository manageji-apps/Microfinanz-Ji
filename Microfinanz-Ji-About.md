![Microfinanz Ji logo](Microfinanz-Ji-logo.png)

# Microfinanz Ji

**Microfinance Management System**

Manages group lending: self-help groups, small loans, weekly or monthly collections and savings.

Microfinanz Ji runs on **Android phones** and **Windows PCs**, keeps working **without internet**, and shares your organisation's data safely between everyone who uses it.

---

## Who is it for?

Everyone in your organisation gets a role, and sees only what that role needs.

| Role | What they can do |
|---|---|
| **Organisation Admin** | Everything: all records, users, settings and reports. |
| **Branch Manager** | All data, products, approvals and reports. |
| **Field Officer** | Groups, members, loans, collections and savings. |
| **Accountant** | Disbursement, collections and reports. |
| **Viewer / Auditor** | Read-only: every record and the reports; cannot change anything. |
| **Member / Group Leader** | Sees own loans and instalments (matched by mobile number). |

---

## What you can manage

Microfinanz Ji has 6 main areas:

- **Groups**
- **Members**
- **Loan products**
- **Loans**
- **Collections**
- **Savings**

### Groups

**You record:** Name, Centre, Leader, Meeting day.
- **Meeting day:** Mon / Tue / Wed / Thu / Fri / Sat / Sun
- **Shows what belongs to it:** members, on the same screen.

### Members

**You record:** Name, Group, Mobile, KYC details, Savings.
- **Linked to:** group, so you pick them from a list instead of retyping.
- **Shows what belongs to it:** loans, on the same screen.

### Loan products

**You record:** Name, Min amount, Max amount, Flat interest %, Instalments, Frequency.
- **Frequency:** Weekly / Monthly

### Loans

**You record:** Member, Loan product, Amount, Flat interest %, Instalments, Frequency, First due, Instalment, Insurance, Scheduled, Mobile, Status.
- **Frequency:** Weekly / Monthly
- **Status:** Applied / Approved / Disbursed / Closed / Written off
- **Linked to:** member, loan product, so you pick them from a list instead of retyping.
- **Numbered automatically:** MFL-yyyy-nnn.
- **Shows what belongs to it:** instalments, on the same screen.
- **One-tap actions:** “Approve”, “Close”, “Request write-off”. Available to: Organisation Admin, Branch Manager.
- **One-tap action:** “Disburse”. Available to: Organisation Admin, Branch Manager, Accountant.

### Collections

**You record:** Loan, Inst no, Due date, Amount, Paid, Paid on, Receipt no, Mobile, Status.
- **Status:** Due / Part paid / Paid
- **Linked to:** loan, so you pick them from a list instead of retyping.
- **Colour-coded rows:** light red when overdue or expired, orange when due soon, green when fine.
- **One-tap action:** “Collect”. Available to: Organisation Admin, Branch Manager, Field Officer, Accountant.

### Savings

**You record:** Member, Sav date, Kind, Amount, Receipt no.
- **Kind:** Deposit / Withdrawal
- **Linked to:** member, so you pick them from a list instead of retyping.

### Smart behaviour

- One-tap action buttons on records (such as Approve, Renew or Resolve), shown for each area above.
- Approvals can only be given by the roles allowed to give them. This is checked on the device and again in the organisation's shared sheet.
- Totals, balances and stock levels update by themselves from the records beneath them.
- People with the portal role (the Member / Group Leader role) sign in with their mobile number and see only their own records.

---

## Alerts that tell you what needs attention

Rows are colour-coded, and an alerts screen lists everything that needs attention. It is worked out on your own device, so it works offline too.

- 🔴 **Light red**: Overdue. Instalment unpaid past due date.
- 🟠 **Orange**: Due soon. Collection day within the alert period.
- 🟢 **Green**: Paid. Instalment collected.

---

## Dashboard, search and reports

- **Dashboard:** the figures that matter at a glance, items that need attention, and shortcuts to every area.
- **Search:** one search box across everything you are allowed to see.
- **9 ready-made reports:**

  - Groups
  - Members
  - Loan products
  - Loans
  - Loans by status
  - Collections
  - Collections by status
  - Overdue collections
  - Savings

  Choose a report and a period, view it on screen, or download it as **Excel, PDF or CSV**.

---

## Who can see and change what

*Edit* means the role can add and change records; *View* means read-only.

| Module | Organisation Admin | Branch Manager | Field Officer | Accountant | Viewer / Auditor | Member / Group Leader |
|---|---|---|---|---|---|---|
| Groups | Edit | Edit | Edit | View | View | – |
| Members | Edit | Edit | Edit | View | View | View |
| Loan products | Edit | Edit | View | View | View | – |
| Loans | Edit | Edit | Edit | Edit | View | View |
| Collections | Edit | Edit | Edit | Edit | View | View |
| Savings | Edit | Edit | Edit | Edit | View | – |

People can be assigned to specific branches, and then see only the records of the branches they belong to. This is checked on the device **and again** in the organisation's shared sheet, so hiding a screen is never the only protection.

---

## Works without internet

Every phone and PC keeps its own copy of your data. You can add and change records anywhere, with or without a connection. When the internet is available, the app shares changes with your organisation's **own Google Sheet**, which holds the shared copy. There is no other server and no subscription server to depend on.

If two people change the same record at the same time, the app shows both versions **side by side** and lets you choose which to keep. Nothing is overwritten silently.

---

## Signing in (no passwords to remember)

1. **The administrator sets up the organisation once.** Choose *I am the admin*, enter your mobile number, name and organisation name, and connect the organisation's own Google Sheet by pasting a small script (an in-app guide walks you through it, with a *Copy script* button). The organisation is created and an **invite code** is shown.
2. **Each team member asks for access.** Choose *I am a user*, enter your mobile number, name and the invite code, and tap *Request access*.
3. **The administrator approves** the request under *Users & roles* and gives the person one or more roles.
4. From then on the app **opens straight in**. Each approved device keeps its own secret key; the shared sheet stores only a fingerprint of it.

The administrator can approve or reject requests, change roles, disable a person who has left, sign everyone out of every device, and recover the organisation on a new phone or PC with the admin key.

---

## Backup, history and your data

- **Password-protected backups:** create an encrypted backup of everything on your device, store it wherever you like, and check that it can be restored.
- **Change history:** an audit log records who changed what, and when.
- **Your own logo and organisation name:** the administrator can set them in the app.
- **Your data is yours:** it lives on your devices and in your own Google Sheet.

---

## Where things stand today

The **Android app** and the **Windows app** are both built (27 Nov 2026) and have passed our automated checks of the screens, forms, reports and business rules, and of the permission rules in the shared sheet.

**What this means for you**

- The Android app is a ready-to-install file and the Windows app is a ready-to-run folder. Neither is in the Google Play Store or the Microsoft Store yet.
- We have not yet tried them on real devices in the field. If you would like to pilot it with your team, contact us.

**Not included yet**

- Push notifications
- Photo / file upload (links only)
- Configurable alert periods
- Print layouts

---

## Frequently asked questions

**Do we need internet to use Microfinanz Ji?**  
No. Everything works offline. Internet is only needed to share changes between devices.

**Where is our data stored?**  
On each device, and in a Google Sheet that belongs to your organisation. We do not keep your data on our servers.

**Can several people use it at once?**  
Yes. Each person is approved by the administrator and given a role. Changes are shared when devices connect.

**What if someone leaves the organisation?**  
The administrator disables the account, and can sign that person out of every device.

**We have more than one branch. Can each see its own records?**  
Yes. Assign people to a branch and they see only that branch's records.

**Can I take my data out?**  
Yes. Every report can be downloaded as Excel, PDF or CSV, and encrypted backups can be created at any time.

**Is there an iPhone version?**  
Not yet. Today there are Android and Windows apps.
