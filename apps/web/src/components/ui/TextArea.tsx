import { type TextareaHTMLAttributes, useId } from 'react'
import { cn } from '../../lib/cn'
import { Field } from './Field'
import { describedBy } from './fieldParts'

type TextAreaProps = Omit<TextareaHTMLAttributes<HTMLTextAreaElement>, 'id'> & {
  label: string
  error?: string
  hint?: string
}

const textAreaClass =
  'min-h-20 min-w-0 flex-1 resize-y bg-transparent py-2.5 text-sm text-foreground outline-none placeholder:text-muted-foreground disabled:cursor-not-allowed'

export function TextArea({ label, error, hint, className, ...rest }: TextAreaProps) {
  const id = useId()
  return (
    <Field id={id} label={label} error={error} hint={hint} multiline>
      <textarea
        {...rest}
        id={id}
        className={cn(textAreaClass, className)}
        aria-invalid={error ? true : undefined}
        aria-describedby={describedBy(id, error, hint)}
      />
    </Field>
  )
}
