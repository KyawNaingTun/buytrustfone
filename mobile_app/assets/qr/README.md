Place merchant QR PNGs here. Filename must match `qrAssetPath` in
`lib/features/credits/presentation/screens/topup_request_screen.dart`:

  - `kbzpay.png`     — KBZPay merchant QR
  - `wavemoney.png`  — Wave Money merchant QR

Square images recommended (e.g. 1024x1024). The dialog renders them with
`BoxFit.contain` on a white background. If a file is missing, the dialog
falls back to a localized "QR not available" message.
