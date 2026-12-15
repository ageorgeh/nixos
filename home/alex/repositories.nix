{
  # Each GitHub repository gets a checkout at ~/code/<repository>.
  repositories = [
    "withtabstop/achdNz"
    "withtabstop/aliciaYong"
    # "withtabstop/cjd"
    "withtabstop/deepCutDiva"
    # "withtabstop/diagNose"
    # "withtabstop/keirMathews"
    "withtabstop/neuartica"
    # "withtabstop/patriciaW"
    # "withtabstop/yaHui"

    "ageorgeh/distill"
    # "ageorgeh/investing"
    # "ageorgeh/resume"
    # "ageorgeh/tax"
  ];

  # Each entry maps a checkout folder to its initial branch.
  # Existing checkouts are always left alone.
  worktrees = {
    "withtabstop/cms" = {
      # Create these local branches from the default branch if missing.
      work-1 = "work-1";
      work-2 = "work-2";
      work-3 = "work-3";
    };

    "withtabstop/emulsive" = {
      emulsive-1 = "setup";
      emulsive-2 = "main";
    };
  };
}
