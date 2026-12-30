import type { Category, MonthlyExpense } from "@spendly/api-client";
import { CircleCheck, Clock, Tags, Trash2, X } from "lucide-react";
import { useState } from "react";
import { Button, DetailsModal, Select } from "../../components/app";

type BulkBarProps = {
  rows: MonthlyExpense[];
  busy: boolean;
  onChangeCategory: () => void;
  onPay: (paid: boolean) => void;
  onDelete: () => void;
  onClear: () => void;
};

export function BulkBar({
  rows,
  busy,
  onChangeCategory,
  onPay,
  onDelete,
  onClear,
}: BulkBarProps) {
  return (
    <section
      aria-label="Ações em lote"
      className="sticky top-2 z-10 flex animate-in flex-wrap items-center gap-3 rounded-2xl bg-primary px-5 py-3 text-primary-foreground shadow-card duration-200 fade-in"
    >
      <p className="mr-auto text-sm font-semibold" aria-live="polite">
        {rows.length === 1 ? "1 selecionada" : `${rows.length} selecionadas`}
      </p>
      <Button
        variant="secondary"
        size="sm"
        disabled={busy}
        icon={<Tags aria-hidden="true" />}
        onClick={onChangeCategory}
      >
        Trocar categoria
      </Button>
      <Button
        variant="secondary"
        size="sm"
        disabled={busy}
        icon={<CircleCheck aria-hidden="true" />}
        onClick={() => onPay(true)}
      >
        Marcar como paga
      </Button>
      <Button
        variant="secondary"
        size="sm"
        disabled={busy}
        icon={<Clock aria-hidden="true" />}
        onClick={() => onPay(false)}
      >
        Marcar como pendente
      </Button>
      <Button
        variant="destructive"
        size="sm"
        disabled={busy}
        icon={<Trash2 aria-hidden="true" />}
        onClick={onDelete}
      >
        Excluir
      </Button>
      <Button
        variant="secondary"
        size="sm"
        disabled={busy}
        icon={<X aria-hidden="true" />}
        onClick={onClear}
      >
        Limpar
      </Button>
    </section>
  );
}

type BulkCategoryModalProps = {
  count: number;
  categories: Category[];
  onApply: (categoryId: string) => void;
  onClose: () => void;
};

export function BulkCategoryModal({
  count,
  categories,
  onApply,
  onClose,
}: BulkCategoryModalProps) {
  const [categoryId, setCategoryId] = useState("");
  return (
    <DetailsModal
      title={`Trocar categoria de ${count} ${count === 1 ? "despesa" : "despesas"}`}
      onClose={onClose}
    >
      <div className="flex flex-col gap-4">
        <Select
          label="Nova categoria"
          placeholder="Escolha a categoria"
          options={categories
            .filter((category) => !category.archived)
            .map((category) => ({
              value: category.id,
              label: category.name,
              color: category.color,
            }))}
          value={categoryId}
          onChange={(event) => setCategoryId(event.target.value)}
        />
        <p className="text-sm text-muted-foreground">
          Valor, data e parcelas não mudam, então despesas com parcela paga
          também podem trocar de categoria. Despesas fixas mudam só neste mês.
        </p>
        <div className="form-actions">
          <Button variant="secondary" onClick={onClose}>
            Cancelar
          </Button>
          <Button
            disabled={categoryId === ""}
            onClick={() => onApply(categoryId)}
          >
            Aplicar
          </Button>
        </div>
      </div>
    </DetailsModal>
  );
}

type BulkDeleteModalProps = {
  rows: MonthlyExpense[];
  blocked: number;
  onConfirm: () => void;
  onClose: () => void;
};

export function BulkDeleteModal({
  rows,
  blocked,
  onConfirm,
  onClose,
}: BulkDeleteModalProps) {
  const deletable = rows.length - blocked;
  return (
    <DetailsModal
      title={`Excluir ${deletable} ${deletable === 1 ? "despesa" : "despesas"}?`}
      onClose={onClose}
    >
      <div className="flex flex-col gap-4">
        <p className="text-sm text-muted-foreground">
          As despesas selecionadas serão apagadas com todas as parcelas. Essa
          ação não pode ser desfeita.
        </p>
        {blocked > 0 && (
          <p className="text-sm text-warning-text">
            {blocked === 1
              ? "1 despesa tem parcela paga e não será excluída."
              : `${blocked} despesas têm parcela paga e não serão excluídas.`}{" "}
            Marque a parcela como pendente antes, se quiser excluí-la.
          </p>
        )}
        <div className="form-actions">
          <Button variant="secondary" onClick={onClose}>
            Cancelar
          </Button>
          <Button
            variant="destructive"
            disabled={deletable === 0}
            onClick={onConfirm}
          >
            Excluir
          </Button>
        </div>
      </div>
    </DetailsModal>
  );
}
