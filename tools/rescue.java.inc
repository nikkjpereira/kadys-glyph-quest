    // Positive ticket on earned dismissal, negative on cancellation or failure.
    private volatile int rescueResult;
    private volatile int activeTicket;
    public int pollRescue() { return rescueResult; }
    public void cancelRescue() { activeTicket = 0; }
    public void requestRescue(int ticket) {
        rescueResult = 0;
        activeTicket = ticket;
        runOnUiThread(() -> {
            if (activeTicket != ticket || isFinishing()) return;
            com.google.android.gms.ads.rewarded.RewardedAd.load(this,
                "ca-app-pub-3940256099942544/5224354917",
                new com.google.android.gms.ads.AdRequest.Builder().build(),
                new com.google.android.gms.ads.rewarded.RewardedAdLoadCallback() {
                    @Override public void onAdFailedToLoad(com.google.android.gms.ads.LoadAdError error) {
                        if (activeTicket == ticket) rescueResult = -ticket;
                    }
                    @Override public void onAdLoaded(com.google.android.gms.ads.rewarded.RewardedAd ad) {
                        if (activeTicket != ticket || isFinishing() || isDestroyed()) return;
                        ad.setFullScreenContentCallback(new com.google.android.gms.ads.FullScreenContentCallback() {
                            @Override public void onAdDismissedFullScreenContent() {
                                if (activeTicket == ticket) rescueResult = earned ? ticket : -ticket;
                            }
                            @Override public void onAdFailedToShowFullScreenContent(com.google.android.gms.ads.AdError error) {
                                if (activeTicket == ticket) rescueResult = -ticket;
                            }
                        });
                        // Start only in response to the player's explicit request.
                        ad.show(GodotApp.this, reward -> earned = true);
                    }
                    private boolean earned;
                });
        });
    }
