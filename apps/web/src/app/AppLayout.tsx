import { useEffect, useRef, useState } from "react";
import { NavLink, Outlet, useLocation, useSearchParams } from "react-router";
import { Menu, X } from "lucide-react";
import { BackgroundGlow } from "../components/brand/BackgroundGlow";
import { BrandMark } from "../components/brand/BrandMark";
import { MonthPicker } from "../components/ui";
import { cn } from "../lib/cn";
import { isReferenceMonth } from "../lib/referenceMonth";
import { ProfileProvider } from "../profile/ProfileProvider";
import { ProfileSwitch } from "../profile/ProfileSwitch";
import { useProfile } from "../profile/profileContext";
import { ErrorMessage } from "../pages/ErrorMessage";
import { NoCouple } from "../pages/sharedAccount/NoCouple";
import { SettlementEnabledContext } from "../pages/settlement/settlementEnabled";
import { useSettlementGateway } from "../pages/settlement/settlementGateway";
import { useApiResource } from "../pages/expenses/useApiResource";
import { navItems } from "./navigation";
import { UserMenu } from "./UserMenu";
import { QuickAdd } from "./QuickAdd";
import { monthParam, useReferenceMonth } from "./useReferenceMonth";

const profileFreePaths = ["/conta-compartilhada", "/convite"];

export function AppLayout() {
  return (
    <ProfileProvider>
      <AppShell />
    </ProfileProvider>
  );
}

function AppShell() {
  const {
    profile,
    selected,
    account,
    loaded,
    failure,
    reload: reloadProfile,
  } = useProfile();
  const [month, setMonth] = useReferenceMonth();
  const [params] = useSearchParams();
  const location = useLocation();
  const [menuOpen, setMenuOpen] = useState(false);
  const [lastPathname, setLastPathname] = useState(location.pathname);
  const [revision, setRevision] = useState(0);
  const menuButtonRef = useRef<HTMLButtonElement>(null);
  const firstLinkRef = useRef<HTMLAnchorElement>(null);

  if (lastPathname !== location.pathname) {
    setLastPathname(location.pathname);
    setMenuOpen(false);
  }

  useEffect(() => {
    if (!menuOpen) return;
    firstLinkRef.current?.focus();
    const closeOnEscape = (event: KeyboardEvent) => {
      if (event.key === "Escape") {
        setMenuOpen(false);
        menuButtonRef.current?.focus();
      }
    };
    document.addEventListener("keydown", closeOnEscape);
    return () => document.removeEventListener("keydown", closeOnEscape);
  }, [menuOpen]);

  const monthInUrl = isReferenceMonth(params.get(monthParam) ?? "");
  const search = monthInUrl
    ? `?${new URLSearchParams({ [monthParam]: month })}`
    : "";

  const settlementGateway = useSettlementGateway();
  const coupleActive = selected === "COUPLE" && account != null;
  const settlementResource = useApiResource<boolean | undefined>(
    `settlement-enabled:${coupleActive}:${month}`,
    () =>
      coupleActive
        ? settlementGateway.get(month).then((settlement) => settlement.enabled)
        : Promise.resolve(undefined),
  );
  const settlementEnabled = {
    enabled: settlementResource.data,
    reload: settlementResource.reload,
  };

  return (
    <SettlementEnabledContext value={settlementEnabled}>
      <div className="relative min-h-dvh desk:grid desk:grid-cols-[272px_minmax(0,1fr)]">
        <BackgroundGlow />
        <a
          className="fixed -top-24 left-4 z-60 rounded-lg bg-primary px-4 py-2 text-sm font-semibold text-primary-foreground shadow-lg transition-[top] focus:top-4"
          href="#conteudo"
        >
          Pular para o conteúdo
        </a>
        <aside
          id="menu-principal"
          className={cn(
            "fixed inset-y-0 left-0 z-50 flex w-[min(288px,85vw)] flex-col gap-8 border-r border-border/60 bg-card px-4 py-5 desk:backdrop-blur-xl",
            "transition-[translate,visibility,box-shadow] duration-300 ease-[cubic-bezier(0.32,0.72,0,1)]",
            "desk:visible desk:sticky desk:top-0 desk:h-dvh desk:w-auto desk:translate-x-0 desk:bg-card/70 desk:shadow-none",
            menuOpen
              ? "visible translate-x-0 shadow-float"
              : "invisible -translate-x-full",
          )}
        >
          <NavLink
            to={{ pathname: "/", search }}
            className="self-start rounded-xl px-2 py-1 outline-none focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2 focus-visible:ring-offset-background"
          >
            <BrandMark />
          </NavLink>
          <ProfileSwitch />
          <nav aria-label="Principal">
            <p
              className="mb-2 px-3 text-xs font-semibold tracking-wider text-muted-foreground uppercase"
              aria-hidden="true"
            >
              Menu
            </p>
            <ul className="flex flex-col gap-1">
              {navItems
                .filter(
                  (item) =>
                    !item.coupleOnly ||
                    (selected === "COUPLE" &&
                      settlementEnabled.enabled !== false),
                )
                .map((item, index) => (
                  <li key={item.path}>
                    <NavLink
                      ref={index === 0 ? firstLinkRef : undefined}
                      to={{ pathname: item.path, search }}
                      end={item.path === "/"}
                      className={({ isActive }) =>
                        cn(
                          "group relative flex h-11 items-center gap-3 rounded-xl px-3 text-sm font-medium text-muted-foreground outline-none",
                          "transition-all duration-200 hover:bg-secondary/70 hover:text-foreground focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2 focus-visible:ring-offset-background",
                          isActive &&
                            "bg-secondary font-semibold text-foreground shadow-xs",
                        )
                      }
                    >
                      {({ isActive }) => (
                        <>
                          <span
                            className={cn(
                              "absolute inset-y-2 left-0 w-1 rounded-full bg-linear-to-b from-primary to-accent transition-all duration-300",
                              isActive ? "opacity-100" : "scale-y-0 opacity-0",
                            )}
                            aria-hidden="true"
                          />
                          <item.icon
                            className={cn(
                              "size-[18px] transition-colors duration-200",
                              isActive
                                ? "text-primary"
                                : "group-hover:text-primary",
                            )}
                            aria-hidden="true"
                          />
                          {item.label}
                        </>
                      )}
                    </NavLink>
                  </li>
                ))}
            </ul>
          </nav>
        </aside>
        {menuOpen && (
          <div
            className="fixed inset-0 z-40 animate-in bg-overlay backdrop-blur-[2px] duration-300 fade-in desk:hidden"
            aria-hidden="true"
            onClick={() => setMenuOpen(false)}
          />
        )}
        <div className="flex min-w-0 flex-col" inert={menuOpen}>
          <header className="sticky top-0 z-30 flex flex-wrap items-center gap-x-3 gap-y-2 border-b border-border/60 bg-background/75 px-4 py-2.5 backdrop-blur-xl desk:h-18 desk:flex-nowrap desk:px-8">
            <button
              ref={menuButtonRef}
              type="button"
              className="inline-flex size-11 cursor-pointer items-center justify-center rounded-xl border border-border bg-card text-foreground shadow-xs outline-none transition-colors hover:bg-secondary focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2 focus-visible:ring-offset-background desk:hidden"
              aria-expanded={menuOpen}
              aria-controls="menu-principal"
              onClick={() => setMenuOpen((open) => !open)}
            >
              {menuOpen ? (
                <X className="size-5" aria-hidden="true" />
              ) : (
                <Menu className="size-5" aria-hidden="true" />
              )}
              <span className="sr-only">
                {menuOpen ? "Fechar menu" : "Menu"}
              </span>
            </button>
            <span className="desk:hidden" aria-hidden="true">
              <BrandMark compact />
            </span>
            <div className="order-last flex w-full justify-center desk:order-none desk:w-auto">
              <MonthPicker value={month} onChange={setMonth} />
            </div>
            <UserMenu />
          </header>
          <main id="conteudo" className="flex-1 outline-none" tabIndex={-1}>
            <div
              key={`${location.pathname}:${profile}:${revision}`}
              className="mx-auto w-full max-w-7xl animate-in px-4 pt-6 pb-28 duration-500 ease-out fade-in slide-in-from-bottom-3 desk:px-8 desk:pt-8 desk:pb-32"
            >
              {!loaded ? null : failure ? (
                <ErrorMessage
                  failure={failure}
                  onRetry={() => void reloadProfile()}
                />
              ) : selected === "COUPLE" &&
                !account &&
                !profileFreePaths.includes(location.pathname) ? (
                <NoCouple />
              ) : (
                <Outlet />
              )}
            </div>
          </main>
          {loaded && !failure && !(selected === "COUPLE" && !account) && (
            <QuickAdd onSaved={() => setRevision((current) => current + 1)} />
          )}
        </div>
      </div>
    </SettlementEnabledContext>
  );
}
