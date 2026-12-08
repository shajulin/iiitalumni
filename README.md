# alumni.iiitkottayam.ac.in — static site

Single self-contained page (`index.html`): no build step, no server code. Upload it to the web root of alumni.iiitkottayam.ac.in.

Pages (hash routes): #home, #directory, #achievements, #startups, #events, #news, #global, #gallery, #give, #team, #connect

Visual extras: a sparkling black night-sky background (twinkling stars, shooting stars, cursor glitter) with an on/off button at bottom-right that remembers each visitor's choice; an interactive 3D globe of international partners (drag to rotate). Both switch to a still version when the visitor's device asks for reduced motion.

## Settings (CONFIG block near the bottom of index.html)
- `email` — alumnioffice@iiitkottayam.ac.in (set).
- `bithackUrl` — paste the BitHack'27 registration form link (the QR target). Until set, "Register now" opens an email to the Alumni Office.
- `updateFormUrl` — https://tinyurl.com/2vd9dnyf (set). Every "Update your details" button opens this form in a new tab.
- `paymentUrl` — optional online gateway. Until set, giving is by bank transfer to the ALUMNI IIITK account (Union Bank of India, Palai) shown on the Give page; donors email their UTR via a pre-filled message.
- `convocationGoalDone` — progress for the convocation-sponsorship goal.

## Faculty photos
`FACULTY_PHOTOS` (just after CONFIG) holds the team photos. Dr. Shajulin Benedict loads from sbenedictglobal.com; Dr. A. Balu's photo (and the fallback for Dr. Benedict) is cropped from the BitHack'27 poster. Replace these with the official photos from iiitkottayam.ac.in → Faculty. Patron cards (Director, Registrar, Professor In-charge) show initials until photos are added: paste each photo's address from iiitkottayam.ac.in/#!/admin (right-click the photo → Copy image address) into `CONFIG.patronPhotos`. Only https:// addresses are accepted.

## Logo
The official IIIT Kottayam logo is embedded in the page: the diamond mark in the top bar and as the browser-tab icon, and the full logo in the footer. It no longer loads from iiitkottayam.ac.in.

## Updating alumni data
The directory is the JSON inside `<script id="data">` (1,377 records: B.Tech 2015-2022, M.Tech 2020-2023, PhD). Each record: name, batch, prog, branch, status, org, country, linkedin, conf (high/medium LinkedIn match), headline (LinkedIn headline as of 26 Nov 2026).
International partners are in the PARTNERS array in the script.
Add a `linkedin` URL to make the card open that profile directly; otherwise it opens a LinkedIn people search.
Phone numbers, emails, addresses and dates of birth from the source forms are deliberately NOT included.

## Images
Photos load directly from www.iiitkottayam.ac.in/data/images/home/. For production, copy them into an `images/` folder here and change `CONFIG.imgBase`.

## Alumni startups
Edit the STARTUPS array in the script to add or update alumni-founded companies. The infographic and the international-visit photo are embedded in the page.

## Deploying on the Ubuntu container (nginx, no Docker)

Package contents for deployment:
- `deploy/nginx-alumni.conf`: nginx site config (security headers, compression, no caching of the page)
- `deploy/install-on-ubuntu.sh`: does all the steps below in one go: `sudo bash deploy/install-on-ubuntu.sh`

### Manual steps (on the container, e.g. ssh alumni@192.168.48.50)
    sudo apt-get update
    sudo apt-get install -y nginx unzip
    unzip -o ~/IIITK-Alumni-Website.zip -d ~/alumni-site && cd ~/alumni-site
    sudo install -d -m 755 /var/www/alumni
    sudo install -m 644 index.html /var/www/alumni/index.html
    sudo install -m 644 deploy/nginx-alumni.conf /etc/nginx/sites-available/alumni.conf
    sudo ln -sf /etc/nginx/sites-available/alumni.conf /etc/nginx/sites-enabled/alumni.conf
    sudo rm -f /etc/nginx/sites-enabled/default
    sudo nginx -t
    sudo systemctl enable --now nginx && sudo systemctl reload nginx   # without systemd: sudo nginx  (or sudo nginx -s reload)
    curl -I http://localhost/        # expect 200 OK and Content-Security-Policy

Update later: `sudo install -m 644 index.html /var/www/alumni/index.html` (no restart needed).

### Public access and HTTPS
1. Ask the network team for DNS alumni.iiitkottayam.ac.in -> institute public IP, with ports 80/443 forwarded to the container (or the institute reverse proxy forwarding to it).
2. Get HTTPS in ONE of these ways:

**A. Institute certificate (recommended for an internal container).** Ask the IT/network team for the certificate of alumni.iiitkottayam.ac.in or the wildcard *.iiitkottayam.ac.in (certificate + intermediate chain as one "fullchain" file, and the private key). Then:
       sudo install -d -m 700 /etc/ssl/alumni
       sudo install -m 644 fullchain.pem /etc/ssl/alumni/fullchain.pem
       sudo install -m 600 privkey.pem   /etc/ssl/alumni/privkey.pem
       sudo install -m 644 deploy/nginx-alumni-https.conf /etc/nginx/sites-available/alumni.conf
       sudo nginx -t && (sudo systemctl reload nginx || sudo nginx -s reload)
   (If you received a .crt and a CA bundle: `cat alumni.crt ca-bundle.crt > fullchain.pem`.)

**B. Institute reverse proxy does HTTPS.** Nothing to install here; keep deploy/nginx-alumni.conf (port 80) and let the proxy forward to 192.168.48.50:80.

**C. Let's Encrypt with certbot** (only if the container is reachable from the internet on port 80):
       sudo apt-get update
       sudo apt-get install -y certbot python3-certbot-nginx
       sudo certbot --nginx -d alumni.iiitkottayam.ac.in

### Troubleshooting certbot
- "Unable to locate package certbot / python3-certbot-nginx": enable the universe repository:
      sudo apt-get install -y software-properties-common && sudo add-apt-repository -y universe && sudo apt-get update
- apt cannot connect / times out: the container has no internet; set the campus proxy:
      echo 'Acquire::http::Proxy "http://PROXY_HOST:PORT/"; Acquire::https::Proxy "http://PROXY_HOST:PORT/";' | sudo tee /etc/apt/apt.conf.d/95proxy
- certbot installs but fails with "Timeout during connect", "Connection refused", "NXDOMAIN" or "unauthorized": Let's Encrypt cannot reach the container from the internet (192.168.48.50 is a private address, or DNS/port 80 is not set up yet). Use option A or B, or ask the network team to forward public port 80 to the container first.
- "Could not automatically find a matching server block": run certbot once deploy/nginx-alumni.conf (server_name alumni.iiitkottayam.ac.in) is installed and `sudo nginx -t` passes.

### Checks after going live
- https://alumni.iiitkottayam.ac.in opens with a padlock; http:// redirects to https://
- `curl -I https://alumni.iiitkottayam.ac.in` shows Content-Security-Policy and X-Frame-Options
- If you later load images from another website, add that host to `img-src` in /etc/nginx/sites-available/alumni.conf, then `sudo nginx -t && sudo nginx -s reload`.
