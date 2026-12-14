ISRG Root X1 public root certificate
Source: https://letsencrypt.org/certs/isrgrootx1.pem
Subject: CN=ISRG Root X1, O=Internet Security Research Group, C=US
SHA-256 of DER certificate:
96bcec06264976f37460779acf28c5a7cfe8a3c0aae11a8ffcee05c0bddf08c6

Included to support Android 6 devices whose system certificate store predates
this root. The app adds it to the standard Dart SecurityContext before starting
network operations. Existing trusted roots, hostname checks, expiry checks and
certificate-chain verification remain enabled. No private keys are included.
