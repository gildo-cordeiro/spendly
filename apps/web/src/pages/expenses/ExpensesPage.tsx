import type { ExpenseRequest, MonthlyExpense } from "@spendly/api-client";
import {
  ArrowLeftRight,
  CircleCheck,
  Download,
  Clock,
  Pencil,
  Plus,
  StickyNote,
  Trash2,
} from "lucide-react";
import { use, useEffect, useId, useRef, useState } from "react";
import type { ApiFailure } from "../../api/apiFailure";
import { useReferenceMonth } from "../../app/useReferenceMonth";
import {
  Alert,
  Button,
  Card,
  DetailsModal,
  Select,
  Table,
  type TableColumn,
  type TableFooterRow,
  TextInput,
} from "../../components/ui";
import { cn } from "../../lib/cn";
import { formatDate, todayIsoDate } from "../../lib/dates";
import { formatBrl } from "../../lib/money";
import { type Profile, ProfileContext } from "../../profile/profileContext";
import { formatReferenceMonth } from "../../lib/referenceMonth";
import { useDocumentTitle } from "../auth/useDocumentTitle";
import { BulkBar, BulkCategoryModal, BulkDeleteModal } from "./BulkBar";
import {
  type BulkResult,
  changeCategory,
  deleteMany,
  hasPaidInstallment,
  setPaid,
} from "./bulkActions";
import { ExpenseForm } from "./ExpenseForm";
import {
  isPaymentMethod,
  paymentMethodLabels,
  paymentMethodOptions,
} from "./expenseLabels";
import {
  type Sort,
  type SortKey,
  type StatusFilter,
  filterExpenses,
  sortExpenses,
} from "./expenseSorting";
import { type ExpenseFilters, useExpensesGateway } from "./expensesGateway";
import { cardLabel } from "../cards/cardLabels";
import { ErrorMessage } from "../ErrorMessage";
import { PageHeader } from "../PageHeader";
import { ExportMonthModal } from "./ExportMonthModal";
import {
  MonthTotals,
  MonthTotalsSkeleton,
  type MonthTotalsValues,
} from "../summary/MonthTotals";
import { toFailure, useApiResource } from "./useApiResource";

export const pageSize = 20;

function profileName(profile: Profile) {
  return profile === "COUPLE" ? "Casal" : "Pessoal";
}

function useProfileOrDefault() {
  const state = use(ProfileContext);
  return {
    profile: state?.profile ?? "PERSONAL",
    account: state?.account ?? null,
  };
}

type BulkDialog = "category" | "delete";

function bulkMessage(result: BulkResult, verb: string): string {
  const parts = [`${result.done} ${verb}`];
  if (result.skipped > 0)
    parts.push(`${result.skipped} já estavam assim ou não puderam mudar`);
  return `${parts.join("; ")}.`;
}

type Editing = { mode: "create" } | { mode: "edit"; row: MonthlyExpense };

const statusOptions = [
  { value: "pending", label: "Pendente" },
  { value: "paid", label: "Paga" },
];

const sortOptions: { value: SortKey; label: string }[] = [
  { value: "date", label: "Data" },
  { value: "description", label: "Descrição" },
  { value: "category", label: "Categoria" },
  { value: "paymentMethod", label: "Forma de pagamento" },
  { value: "amount", label: "Valor total" },
  { value: "installment", label: "Parcela" },
  { value: "monthlyAmount", label: "Valor do mês" },
  { value: "status", label: "Status" },
  { value: "registeredBy", label: "Responsável" },
];

const withoutCardValue = "none";

export function ExpensesPage() {
  useDocumentTitle("Planilha");
  const gateway = useExpensesGateway();
  const { profile, account } = useProfileOrDefault();
  const otherProfile = profile === "COUPLE" ? "PERSONAL" : "COUPLE";
  const [month] = useReferenceMonth();
  const [filters, setFilters] = useState<ExpenseFilters>({});
  const [search, setSearch] = useState("");
  const [status, setStatus] = useState<StatusFilter>("");
  const [sort, setSort] = useState<Sort>({
    key: "date",
    direction: "ascending",
  });
  const [page, setPage] = useState(1);
  const [editing, setEditing] = useState<Editing>();
  const [exporting, setExporting] = useState(false);
  const [deleting, setDeleting] = useState<MonthlyExpense>();
  const [moving, setMoving] = useState<MonthlyExpense>();
  const [notice, setNotice] = useState<string>();
  const [actionError, setActionError] = useState<string>();
  const [busyRow, setBusyRow] = useState<string>();
  const [selected, setSelected] = useState<ReadonlySet<string>>(new Set());
  const [bulkDialog, setBulkDialog] = useState<BulkDialog>();
  const [bulkBusy, setBulkBusy] = useState(false);
  const [bulkFailures, setBulkFailures] = useState<string[]>([]);
  const [focusRequest, setFocusRequest] = useState(0);
  const returnFocus = useRef<HTMLElement | null>(null);
  const headingRef = useRef<HTMLHeadingElement>(null);

  useEffect(() => {
    if (focusRequest === 0) return;
    const target = returnFocus.current;
    if (target?.isConnected) target.focus();
    else headingRef.current?.focus();
  }, [focusRequest]);

  const expenses = useApiResource(
    `expenses:${month}:${filters.categoryId ?? ""}:${filters.paymentMethod ?? ""}:${filters.cardId ?? ""}:${filters.withoutCard ?? ""}`,
    () => gateway.listExpenses(month, filters),
  );
  const summary = useApiResource(`summary:${month}`, () =>
    gateway.monthlySummary(month),
  );
  const categories = useApiResource("categories", () =>
    gateway.listCategories(),
  );
  const cards = useApiResource("cards", () => gateway.listCards());

  const monthName = formatReferenceMonth(month).toLocaleLowerCase("pt-BR");
  const visible = sortExpenses(
    filterExpenses(expenses.data ?? [], search, status),
    sort,
  );
  const pageCount = Math.max(1, Math.ceil(visible.length / pageSize));
  const currentPage = Math.min(page, pageCount);
  const pageRows = visible.slice(
    (currentPage - 1) * pageSize,
    currentPage * pageSize,
  );
  const selectedVisible = visible.filter((row) => selected.has(rowKey(row)));
  const selectedRows = selectedVisible;
  const allSelected =
    visible.length > 0 && selectedVisible.length === visible.length;
  const filtered =
    search.trim() !== "" ||
    status !== "" ||
    filters.categoryId !== undefined ||
    filters.paymentMethod !== undefined ||
    filters.cardId !== undefined ||
    filters.withoutCard === true;
  const sumRows = (rows: MonthlyExpense[]) => ({
    total: rows.reduce((sum, row) => sum + row.expense.amountCents, 0),
    month: rows.reduce((sum, row) => sum + row.installment.amountCents, 0),
  });
  const countLabel = (count: number) =>
    count === 1 ? "1 despesa" : `${count} despesas`;
  const footerRows: TableFooterRow[] = [];
  if (selectedRows.length > 0) {
    const sums = sumRows(selectedRows);
    footerRows.push({
      key: "selected",
      label: `Total dos selecionados · ${countLabel(selectedRows.length)}`,
      highlighted: true,
      cells: {
        amount: formatBrl(sums.total),
        monthlyAmount: formatBrl(sums.month),
      },
    });
  }
  if (visible.length > 0) {
    const sums = sumRows(visible);
    footerRows.push({
      key: "filtered",
      label: `${filtered ? "Total dos filtrados" : "Total do mês"} · ${countLabel(visible.length)}`,
      cells: {
        amount: formatBrl(sums.total),
        monthlyAmount: formatBrl(sums.month),
      },
    });
  }

  const cardFilterOptions = [
    { value: withoutCardValue, label: "Sem cartão" },
    ...(cards.data ?? []).map((card) => ({
      value: card.id,
      label: card.archived ? `${cardLabel(card)} (arquivado)` : cardLabel(card),
      color: card.color,
    })),
  ];
  const cardFilterValue = filters.withoutCard
    ? withoutCardValue
    : (filters.cardId ?? "");

  function updateFilters(next: ExpenseFilters) {
    setFilters(next);
    setPage(1);
  }

  function toggleSort(key: SortKey) {
    setSort((current) =>
      current.key === key
        ? {
            key,
            direction:
              current.direction === "ascending" ? "descending" : "ascending",
          }
        : { key, direction: "ascending" },
    );
  }

  function rememberFocus(target: HTMLElement | null) {
    returnFocus.current = target;
  }

  function closeEditing() {
    setEditing(undefined);
    setFocusRequest((current) => current + 1);
  }

  function refresh(message: string) {
    setNotice(message);
    setBulkFailures([]);
    setActionError(undefined);
    expenses.reload();
    summary.reload();
  }

  async function save(request: ExpenseRequest) {
    if (editing?.mode === "edit") {
      await gateway.updateExpense(editing.row.expense.id, request);
      closeEditing();
      refresh("Despesa atualizada.");
    } else {
      await gateway.createExpense(request);
      closeEditing();
      refresh("Despesa cadastrada.");
    }
  }

  async function moveToOtherProfile(row: MonthlyExpense) {
    const target = profile === "COUPLE" ? "PERSONAL" : "COUPLE";
    setBusyRow(rowKey(row));
    setNotice(undefined);
    setActionError(undefined);
    try {
      await gateway.moveExpense(row.expense.id, target);
      if (editing?.mode === "edit" && editing.row.expense.id === row.expense.id)
        setEditing(undefined);
      refresh(
        `${row.expense.description} movida para o perfil ${profileName(target)}.`,
      );
    } catch (error) {
      setActionError(toFailure(error).message);
    } finally {
      setBusyRow(undefined);
    }
  }

  async function togglePaid(row: MonthlyExpense) {
    const key = rowKey(row);
    setBusyRow(key);
    setNotice(undefined);
    setActionError(undefined);
    try {
      if (row.installment.paid) {
        await gateway.unpayInstallment(row.expense.id, row.installment.number);
        refresh(`Parcela de ${row.expense.description} marcada como pendente.`);
      } else {
        await gateway.payInstallment(row.expense.id, row.installment.number);
        refresh(`Parcela de ${row.expense.description} marcada como paga.`);
      }
    } catch (error) {
      setActionError(toFailure(error).message);
    } finally {
      setBusyRow(undefined);
    }
  }

  function toggleRow(row: MonthlyExpense) {
    setSelected((current) => {
      const next = new Set(current);
      const key = rowKey(row);
      if (next.has(key)) next.delete(key);
      else next.add(key);
      return next;
    });
  }

  function toggleAll() {
    setSelected((current) => {
      const next = new Set(current);
      for (const row of visible) {
        if (allSelected) next.delete(rowKey(row));
        else next.add(rowKey(row));
      }
      return next;
    });
  }

  async function runBulk(
    action: () => Promise<BulkResult>,
    verb: string,
  ) {
    setBulkDialog(undefined);
    setBulkBusy(true);
    setNotice(undefined);
    setActionError(undefined);
    setBulkFailures([]);
    try {
      const result = await action();
      refresh(bulkMessage(result, verb));
      setBulkFailures(result.failures);
      setSelected(new Set(result.failedKeys));
    } finally {
      setBulkBusy(false);
    }
  }

  function column(
    key: SortKey,
    header: string,
    render: TableColumn<MonthlyExpense>["render"],
    align?: "end",
  ) {
    return {
      key,
      header,
      render,
      align,
      sort: {
        direction: sort.key === key ? sort.direction : "none",
        onToggle: () => toggleSort(key),
      },
    } satisfies TableColumn<MonthlyExpense>;
  }

  const columns: TableColumn<MonthlyExpense>[] = [
    {
      key: "select",
      header: "Selecionar",
      headerContent: (
        <input
          type="checkbox"
          className="size-4 cursor-pointer accent-primary"
          aria-label="Selecionar todas as despesas listadas"
          checked={allSelected}
          ref={(input) => {
            if (input)
              input.indeterminate = !allSelected && selectedVisible.length > 0;
          }}
          onChange={toggleAll}
        />
      ),
      render: (row) => (
        <input
          type="checkbox"
          className="size-4 max-sm:size-6 cursor-pointer accent-primary"
          aria-label={`Selecionar ${row.expense.description}`}
          checked={selected.has(rowKey(row))}
          onChange={() => toggleRow(row)}
        />
      ),
    },
    column("date", "Data", (row) => formatDate(row.expense.date)),
    column("description", "Descrição", (row) => (
      <span className="flex flex-col">
        <span className="font-medium">{row.expense.description}</span>
        {row.expense.note && (
          <span
            title={row.expense.note}
            className="mt-0.5 inline-flex max-w-xs items-start gap-1 text-xs text-muted-foreground"
          >
            <StickyNote className="mt-0.5 size-3 shrink-0 text-primary" aria-hidden="true" />
            <span className="line-clamp-2">
              <span className="sr-only">Observação: </span>
              {row.expense.note}
            </span>
          </span>
        )}
      </span>
    )),
    column("category", "Categoria", (row) => (
      <span className="inline-flex items-center gap-2">
        <span
          className="size-2 rounded-full bg-linear-to-br from-primary to-accent"
          aria-hidden="true"
        />
        {row.expense.category.name}
      </span>
    )),
    column(
      "paymentMethod",
      "Forma de pagamento",
      (row) => (
        <span className="flex flex-col">
          {paymentMethodLabels[row.expense.paymentMethod]}
          {row.expense.card && (
            <span className="mt-0.5 inline-flex items-center gap-1.5 text-xs text-muted-foreground">
              <span
                className="size-2.5 rounded-full"
                style={{ backgroundColor: row.expense.card.color }}
                aria-hidden="true"
              />
              {cardLabel(row.expense.card)}
            </span>
          )}
        </span>
      ),
    ),
    column(
      "amount",
      "Valor total",
      (row) => formatBrl(row.expense.amountCents),
      "end",
    ),
    column("installment", "Parcela", (row) =>
      row.expense.installmentCount === 1
        ? "À vista"
        : `${row.installment.number} de ${row.expense.installmentCount}`,
    ),
    column(
      "monthlyAmount",
      "Valor do mês",
      (row) => formatBrl(row.installment.amountCents),
      "end",
    ),
    column("status", "Status", (row) => (
      <button
        type="button"
        className={cn(
          "inline-flex h-8 max-sm:h-11 cursor-pointer items-center gap-1.5 rounded-full px-3 text-xs font-semibold outline-none transition-all duration-200",
          "hover:shadow-sm active:scale-95 focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2 focus-visible:ring-offset-background disabled:cursor-wait disabled:opacity-60",
          row.installment.paid
            ? "bg-success-soft text-success-text hover:bg-success/15"
            : "bg-warning-soft text-warning-text hover:bg-warning/20",
        )}
        aria-label={
          row.installment.paid
            ? `Paga. Marcar ${row.expense.description} como pendente`
            : `Pendente. Marcar ${row.expense.description} como paga`
        }
        title={
          row.installment.paid ? "Marcar como pendente" : "Marcar como paga"
        }
        disabled={busyRow === rowKey(row)}
        onClick={() => void togglePaid(row)}
      >
        {row.installment.paid ? (
          <CircleCheck className="size-3.5" aria-hidden="true" />
        ) : (
          <Clock className="size-3.5" aria-hidden="true" />
        )}
        {row.installment.paid ? "Paga" : "Pendente"}
      </button>
    )),
    column(
      "registeredBy",
      "Responsável",
      (row) => row.expense.registeredBy.name,
    ),
    {
      key: "actions",
      header: "Ações",
      render: (row) => (
        <div className="flex justify-end gap-1">
          <button
            type="button"
            className={iconButtonClass}
            aria-label={`Editar ${row.expense.description}`}
            title="Editar"
            onClick={(event) => {
              rememberFocus(event.currentTarget);
              setNotice(undefined);
              setEditing({ mode: "edit", row });
            }}
          >
            <Pencil className="size-4" aria-hidden="true" />
          </button>
          {account && (
            <button
              type="button"
              className={iconButtonClass}
              aria-label={`Mover ${row.expense.description} para o ${profileName(otherProfile)}`}
              title={`Mover para o ${profileName(otherProfile)}`}
              disabled={busyRow === rowKey(row)}
              onClick={() => setMoving(row)}
            >
              <ArrowLeftRight className="size-4" aria-hidden="true" />
            </button>
          )}
          <button
            type="button"
            className={cn(
              iconButtonClass,
              "hover:bg-destructive-soft hover:text-destructive-text",
            )}
            aria-label={`Excluir ${row.expense.description}`}
            title="Excluir"
            onClick={(event) => {
              rememberFocus(event.currentTarget);
              setNotice(undefined);
              setActionError(undefined);
              setDeleting(row);
            }}
          >
            <Trash2 className="size-4" aria-hidden="true" />
          </button>
        </div>
      ),
    },
  ];

  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title="Planilha"
        titleRef={headingRef}
        eyebrow={formatReferenceMonth(month)}
        description="Todas as despesas do mês, com parcelas, responsáveis e status."
        actions={
          <div className="flex flex-wrap gap-2">
            <Button
              variant="secondary"
              icon={<Download aria-hidden="true" />}
              onClick={(event) => {
                rememberFocus(event.currentTarget);
                setExporting(true);
              }}
            >
              Exportar
            </Button>
            <Button
              icon={<Plus aria-hidden="true" />}
              onClick={(event) => {
                rememberFocus(event.currentTarget);
                setNotice(undefined);
                setEditing({ mode: "create" });
              }}
            >
              Nova despesa
            </Button>
          </div>
        }
      />

      <MonthSummary
        loading={summary.loading && !summary.data}
        failure={summary.failure}
        totals={summary.data}
        onRetry={summary.reload}
        partial={filtered}
      />

      <div role="status" className="empty:sr-only">
        {notice && <Alert tone="success">{notice}</Alert>}
      </div>
      <div role="alert" className="empty:sr-only">
        {actionError && <Alert tone="error">{actionError}</Alert>}
      </div>

      {exporting && (
        <ExportMonthModal
          month={month}
          profile={profile}
          profileLabel={profileName(profile)}
          onClose={() => setExporting(false)}
        />
      )}

      {editing && (
        <DetailsModal
          title={editing.mode === "edit" ? "Editar despesa" : "Nova despesa"}
          subtitle={
            editing.mode === "edit"
              ? editing.row.expense.description
              : formatReferenceMonth(month)
          }
          wide
          onClose={() => setEditing(undefined)}
        >
          {categories.failure ? (
            <ErrorMessage
              failure={categories.failure}
              onRetry={categories.reload}
            />
          ) : categories.data ? (
            <ExpenseForm
              key={editing.mode === "edit" ? editing.row.expense.id : "new"}
              categories={categories.data}
              cards={cards.data}
              cardsFailed={cards.failure !== undefined}
              expense={
                editing.mode === "edit" ? editing.row.expense : undefined
              }
              defaultDate={defaultDateFor(month)}
              onSubmit={save}
              onCancel={closeEditing}
            />
          ) : (
            <p className="text-sm text-muted-foreground">
              Carregando categorias…
            </p>
          )}
        </DetailsModal>
      )}

      {selectedRows.length > 0 && (
        <BulkBar
          rows={selectedRows}
          busy={bulkBusy}
          onChangeCategory={() => setBulkDialog("category")}
          onPay={(paid) =>
            void runBulk(
              () => setPaid(gateway, selectedRows, paid),
              paid ? "marcadas como pagas" : "marcadas como pendentes",
            )
          }
          onDelete={() => setBulkDialog("delete")}
          onClear={() => setSelected(new Set())}
        />
      )}

      {bulkFailures.length > 0 && (
        <Alert tone="error">
          Algumas despesas não foram alteradas: {bulkFailures.join(" · ")}
        </Alert>
      )}

      {bulkDialog === "category" && categories.data && (
        <BulkCategoryModal
          count={selectedRows.length}
          categories={categories.data}
          onClose={() => setBulkDialog(undefined)}
          onApply={(categoryId) =>
            void runBulk(
              () => changeCategory(gateway, selectedRows, categoryId),
              "com categoria trocada",
            )
          }
        />
      )}

      {bulkDialog === "delete" && (
        <BulkDeleteModal
          rows={selectedRows}
          blocked={selectedRows.filter(hasPaidInstallment).length}
          onClose={() => setBulkDialog(undefined)}
          onConfirm={() =>
            void runBulk(() => deleteMany(gateway, selectedRows), "excluídas")
          }
        />
      )}

      {moving && (
        <Card
          className="flex animate-in flex-col gap-4 border-accent/40 p-6 duration-300 fade-in"
          role="alertdialog"
          aria-label={`Mover ${moving.expense.description}`}
        >
          <div className="flex flex-col gap-1">
            <h2 className="text-lg font-semibold tracking-tight">
              Mover para o {profileName(otherProfile)}?
            </h2>
            <p className="text-sm text-muted-foreground">
              {moving.expense.description} passa a valer no perfil{" "}
              {profileName(otherProfile)}, com a categoria
              {moving.expense.card ? " e o cartão" : ""} de mesmo nome.
              {moving.expense.card
                ? ` Sem cartão com esse nome no ${profileName(otherProfile)}, a despesa fica sem cartão e as parcelas passam a vencer na data da compra.`
                : ""}
            </p>
          </div>
          <div className="flex flex-wrap justify-end gap-3">
            <Button variant="secondary" onClick={() => setMoving(undefined)}>
              Cancelar
            </Button>
            <Button
              onClick={() => {
                const row = moving;
                setMoving(undefined);
                void moveToOtherProfile(row);
              }}
            >
              Mover despesa
            </Button>
          </div>
        </Card>
      )}

      {deleting && (
        <DeleteConfirmation
          row={deleting}
          onCancel={() => {
            setDeleting(undefined);
            setFocusRequest((current) => current + 1);
          }}
          onConfirm={async () => {
            try {
              await gateway.deleteExpense(deleting.expense.id);
              if (
                editing?.mode === "edit" &&
                editing.row.expense.id === deleting.expense.id
              )
                setEditing(undefined);
              returnFocus.current = null;
              refresh("Despesa excluída.");
            } catch (error) {
              setActionError(toFailure(error).message);
            }
            setDeleting(undefined);
            setFocusRequest((current) => current + 1);
          }}
        />
      )}

      <Card
        className="grid grid-cols-[repeat(auto-fit,minmax(min(100%,180px),1fr))] gap-4"
        role="search"
        aria-label="Filtros da planilha"
      >
        <TextInput
          label="Buscar"
          type="search"
          placeholder="Descrição, categoria ou responsável"
          value={search}
          onChange={(event) => {
            setSearch(event.target.value);
            setPage(1);
          }}
        />
        <Select
          label="Categoria"
          placeholder="Todas"
          options={(categories.data ?? []).map((category) => ({
            value: category.id,
            label: category.archived
              ? `${category.name} (arquivada)`
              : category.name,
            color: category.color,
          }))}
          value={filters.categoryId ?? ""}
          onChange={(event) =>
            updateFilters({
              ...filters,
              categoryId: event.target.value || undefined,
            })
          }
        />
        <Select
          label="Forma de pagamento"
          placeholder="Todas"
          options={paymentMethodOptions}
          value={filters.paymentMethod ?? ""}
          onChange={(event) => {
            const value = event.target.value;
            const paymentMethod = isPaymentMethod(value) ? value : undefined;
            const keepsCard =
              paymentMethod === undefined || paymentMethod === "CREDIT";
            updateFilters({
              ...filters,
              paymentMethod,
              ...(keepsCard
                ? {}
                : { cardId: undefined, withoutCard: undefined }),
            });
          }}
        />
        <Select
          label="Cartão"
          placeholder="Todos"
          disabled={
            filters.paymentMethod !== undefined &&
            filters.paymentMethod !== "CREDIT"
          }
          options={cardFilterOptions}
          value={cardFilterValue}
          onChange={(event) => {
            const value = event.target.value;
            updateFilters({
              ...filters,
              cardId:
                value !== "" && value !== withoutCardValue ? value : undefined,
              withoutCard: value === withoutCardValue ? true : undefined,
            });
          }}
        />
        <Select
          label="Status"
          placeholder="Todos"
          options={statusOptions}
          value={status}
          onChange={(event) => {
            const value = event.target.value;
            setStatus(value === "paid" || value === "pending" ? value : "");
            setPage(1);
          }}
        />
        <div className="sm:hidden">
          <Select
            label="Ordenar por"
            options={sortOptions}
            value={sort.key}
            onChange={(event) => {
              const key = sortOptions.find(
                (option) => option.value === event.target.value,
              )?.value;
              if (key) setSort({ key, direction: sort.direction });
            }}
          />
        </div>
        <div className="sm:hidden">
          <Select
            label="Ordem"
            options={[
              { value: "ascending", label: "Crescente" },
              { value: "descending", label: "Decrescente" },
            ]}
            value={sort.direction}
            onChange={(event) =>
              setSort({
                key: sort.key,
                direction:
                  event.target.value === "descending"
                    ? "descending"
                    : "ascending",
              })
            }
          />
        </div>
      </Card>

      {expenses.failure ? (
        <Card>
          <ErrorMessage failure={expenses.failure} onRetry={expenses.reload} />
        </Card>
      ) : expenses.data === undefined ? (
        <Card>
          <div className="flex flex-col gap-3" role="status">
            <span className="sr-only">Carregando despesas…</span>
            {[0, 1, 2].map((item) => (
              <div
                key={item}
                className="h-12 animate-pulse rounded-lg bg-muted"
                aria-hidden="true"
              />
            ))}
          </div>
        </Card>
      ) : (
        <>
          <div
            className={cn(
              "transition-opacity duration-300",
              expenses.loading && "opacity-60",
            )}
            aria-busy={expenses.loading || undefined}
          >
            <Table
              className="[&_td]:sm:whitespace-nowrap"
              caption={`Despesas de ${monthName}`}
              columns={columns}
              rows={pageRows}
              footerRows={footerRows}
              rowKey={rowKey}
              isSelected={(row) => selected.has(rowKey(row))}
              emptyMessage={
                filtered
                  ? "Nenhuma despesa com esses filtros."
                  : `Nenhuma despesa em ${monthName}.`
              }
            />
          </div>
          {pageCount > 1 && (
            <nav
              className="flex items-center justify-center gap-4 text-sm"
              aria-label="Paginação da planilha"
            >
              <Button
                variant="secondary"
                disabled={currentPage === 1}
                onClick={() => setPage(currentPage - 1)}
              >
                Anterior
              </Button>
              <span className="text-muted-foreground" aria-live="polite">
                Página {currentPage} de {pageCount}
              </span>
              <Button
                variant="secondary"
                disabled={currentPage === pageCount}
                onClick={() => setPage(currentPage + 1)}
              >
                Próxima
              </Button>
            </nav>
          )}
        </>
      )}
    </div>
  );
}

const iconButtonClass =
  "inline-flex size-9 max-sm:size-11 cursor-pointer items-center justify-center rounded-lg text-muted-foreground outline-none transition-all duration-200 hover:bg-secondary hover:text-primary active:scale-95 focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2 focus-visible:ring-offset-background";

function rowKey(row: MonthlyExpense): string {
  return `${row.expense.id}:${row.installment.number}`;
}

function defaultDateFor(month: string): string {
  const today = todayIsoDate();
  return today.startsWith(month) ? today : `${month}-01`;
}

type MonthSummaryProps = {
  loading: boolean;
  failure: ApiFailure | undefined;
  totals: MonthTotalsValues | undefined;
  onRetry: () => void;
  partial: boolean;
};

function MonthSummary({
  loading,
  failure,
  totals,
  onRetry,
  partial,
}: MonthSummaryProps) {
  return (
    <Card heading="Resumo do mês">
      {failure ? (
        <ErrorMessage failure={failure} onRetry={onRetry} />
      ) : loading || !totals ? (
        <MonthTotalsSkeleton />
      ) : (
        <>
          <MonthTotals totals={totals} />
          {partial && (
            <p className="mt-4 text-xs text-muted-foreground">
              Os totais consideram o mês inteiro, sem a busca e os filtros de
              categoria, forma de pagamento e status.
            </p>
          )}
        </>
      )}
    </Card>
  );
}

type DeleteConfirmationProps = {
  row: MonthlyExpense;
  onCancel: () => void;
  onConfirm: () => Promise<void>;
};

function DeleteConfirmation({
  row,
  onCancel,
  onConfirm,
}: DeleteConfirmationProps) {
  const [deleting, setDeleting] = useState(false);
  const cancelRef = useRef<HTMLButtonElement>(null);
  const titleId = useId();
  const textId = useId();

  useEffect(() => {
    cancelRef.current?.focus();
  }, []);

  const { expense } = row;
  const installments =
    expense.installmentCount > 1
      ? `, com ${expense.installmentCount} parcelas,`
      : "";
  return (
    <Card
      className="flex animate-in flex-col gap-4 border-destructive/40 p-6 duration-300 fade-in zoom-in-95"
      role="alertdialog"
      aria-labelledby={titleId}
      aria-describedby={textId}
      onKeyDown={(event) => {
        if (event.key === "Escape" && !deleting) onCancel();
      }}
    >
      <div className="flex items-start gap-3">
        <span
          className="grid size-10 shrink-0 place-items-center rounded-xl bg-destructive-soft text-destructive-text"
          aria-hidden="true"
        >
          <Trash2 className="size-5" />
        </span>
        <div className="flex flex-col gap-1">
          <h2 id={titleId} className="text-lg font-semibold tracking-tight">
            Excluir {expense.description}?
          </h2>
          <p id={textId} className="text-sm text-muted-foreground">
            A despesa de {formatBrl(expense.amountCents)}
            {installments} será apagada. Essa ação não pode ser desfeita.
          </p>
        </div>
      </div>
      <div className="flex flex-wrap justify-end gap-3">
        <Button
          ref={cancelRef}
          variant="secondary"
          disabled={deleting}
          onClick={onCancel}
        >
          Cancelar
        </Button>
        <Button
          loading={deleting}
          variant="destructive"
          onClick={async () => {
            setDeleting(true);
            await onConfirm();
          }}
        >
          Excluir despesa
        </Button>
      </div>
    </Card>
  );
}
