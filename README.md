# 7_agnostep-login
Provides a graphic login for Agnostep Desktop 3rd Edition.

> [!CAUTION]
> Do not try to use this module out of [Agnostep Desktop Wizard](../../../agnostep-desktop).

## What it provides

- **lightdm**: still available as a fallback, in the meanwhile.

## Purgatory

- **loginpanel**: we attempted to build and install GNUstep `loginpanel.app` as default Display Manager.
  - Build with PAM: done
  - Install as a service in Systemd: done
  - Testing:
    - Login: works as expected.
    - Logout: buggy. Due to a forked process not killed, popups an Alert panel on logout.
    - Buttons:
      - Restart: ok
      - Power off: not yet tested due to issue above on logout.

> [!NOTE]
> This is a work in progress and many changes could happen in the meanwhile.
