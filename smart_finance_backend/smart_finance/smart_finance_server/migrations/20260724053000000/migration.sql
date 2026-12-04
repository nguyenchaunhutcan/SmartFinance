BEGIN;

CREATE TABLE "finance_settings" (
    "user_id" uuid PRIMARY KEY,
    "monthly_budget" money NOT NULL DEFAULT 0::money,
    "opening_balance" money NOT NULL DEFAULT 0::money,
    "savings_balance" money NOT NULL DEFAULT 0::money,
    "round_up_enabled" boolean NOT NULL DEFAULT true,
    "round_up_unit" money NOT NULL DEFAULT 10000::money,
    "budget_alert_enabled" boolean NOT NULL DEFAULT true,
    "budget_alert_threshold" numeric(4, 3) NOT NULL DEFAULT 0.800,
    "last_budget_alert_month" text,
    "timezone" text NOT NULL DEFAULT 'Asia/Ho_Chi_Minh',
    "updated_at" timestamp with time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "finance_settings_user_fk"
        FOREIGN KEY ("user_id")
        REFERENCES "serverpod_auth_core_user"("id")
        ON DELETE CASCADE,
    CONSTRAINT "finance_settings_monthly_budget_vnd"
        CHECK ("monthly_budget"::numeric >= 0
            AND "monthly_budget"::numeric = trunc("monthly_budget"::numeric)),
    CONSTRAINT "finance_settings_opening_balance_vnd"
        CHECK ("opening_balance"::numeric >= 0
            AND "opening_balance"::numeric = trunc("opening_balance"::numeric)),
    CONSTRAINT "finance_settings_savings_balance_vnd"
        CHECK ("savings_balance"::numeric >= 0
            AND "savings_balance"::numeric = trunc("savings_balance"::numeric)),
    CONSTRAINT "finance_settings_round_up_unit_vnd"
        CHECK ("round_up_unit"::numeric >= 0
            AND "round_up_unit"::numeric = trunc("round_up_unit"::numeric)),
    CONSTRAINT "finance_settings_alert_threshold"
        CHECK ("budget_alert_threshold" BETWEEN 0.700 AND 1.000)
);

CREATE TABLE "recurring_payment" (
    "id" bigserial PRIMARY KEY,
    "user_id" uuid NOT NULL,
    "client_id" text NOT NULL,
    "name" text NOT NULL,
    "amount" money NOT NULL,
    "currency" character(3) NOT NULL DEFAULT 'VND',
    "category" text NOT NULL,
    "schedule_day" smallint NOT NULL,
    "enabled" boolean NOT NULL DEFAULT true,
    "updated_at" timestamp with time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "recurring_payment_user_fk"
        FOREIGN KEY ("user_id")
        REFERENCES "serverpod_auth_core_user"("id")
        ON DELETE CASCADE,
    CONSTRAINT "recurring_payment_client_id_not_blank"
        CHECK (btrim("client_id") <> ''),
    CONSTRAINT "recurring_payment_name_not_blank"
        CHECK (btrim("name") <> ''),
    CONSTRAINT "recurring_payment_amount_vnd"
        CHECK ("amount"::numeric >= 0
            AND "amount"::numeric = trunc("amount"::numeric)),
    CONSTRAINT "recurring_payment_currency_vnd"
        CHECK ("currency" = 'VND'),
    CONSTRAINT "recurring_payment_schedule_day"
        CHECK ("schedule_day" BETWEEN 1 AND 31),
    CONSTRAINT "recurring_payment_user_client_unique"
        UNIQUE ("user_id", "client_id")
);

CREATE TABLE "finance_transaction" (
    "id" bigserial PRIMARY KEY,
    "user_id" uuid NOT NULL,
    "client_id" text NOT NULL,
    "amount" money NOT NULL,
    "currency" character(3) NOT NULL DEFAULT 'VND',
    "type" text NOT NULL,
    "category" text NOT NULL,
    "note" text NOT NULL DEFAULT '',
    "occurred_at" timestamp with time zone NOT NULL,
    "updated_at" timestamp with time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "round_up" money NOT NULL DEFAULT 0::money,
    "receipt_path" text,
    "recurring_source_client_id" text,
    CONSTRAINT "finance_transaction_user_fk"
        FOREIGN KEY ("user_id")
        REFERENCES "serverpod_auth_core_user"("id")
        ON DELETE CASCADE,
    CONSTRAINT "finance_transaction_client_id_not_blank"
        CHECK (btrim("client_id") <> ''),
    CONSTRAINT "finance_transaction_amount_vnd"
        CHECK ("amount"::numeric >= 0
            AND "amount"::numeric = trunc("amount"::numeric)),
    CONSTRAINT "finance_transaction_round_up_vnd"
        CHECK ("round_up"::numeric >= 0
            AND "round_up"::numeric = trunc("round_up"::numeric)),
    CONSTRAINT "finance_transaction_currency_vnd"
        CHECK ("currency" = 'VND'),
    CONSTRAINT "finance_transaction_type"
        CHECK ("type" IN ('INCOME', 'EXPENSE')),
    CONSTRAINT "finance_transaction_user_client_unique"
        UNIQUE ("user_id", "client_id")
);

CREATE TABLE "finance_import_state" (
    "user_id" uuid PRIMARY KEY,
    "source_hash" text NOT NULL,
    "data_completed_at" timestamp with time zone,
    "receipts_completed_at" timestamp with time zone,
    "skipped_receipt_count" integer NOT NULL DEFAULT 0,
    "updated_at" timestamp with time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "finance_import_state_user_fk"
        FOREIGN KEY ("user_id")
        REFERENCES "serverpod_auth_core_user"("id")
        ON DELETE CASCADE,
    CONSTRAINT "finance_import_state_hash_not_blank"
        CHECK (btrim("source_hash") <> ''),
    CONSTRAINT "finance_import_state_skipped_receipts"
        CHECK ("skipped_receipt_count" >= 0)
);

CREATE INDEX "finance_transaction_user_occurred_idx"
    ON "finance_transaction" ("user_id", "occurred_at" DESC);
CREATE INDEX "finance_transaction_user_type_idx"
    ON "finance_transaction" ("user_id", "type");
CREATE INDEX "recurring_payment_user_enabled_idx"
    ON "recurring_payment" ("user_id", "enabled");

INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('smart_finance', '20260724053000000', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260724053000000', "timestamp" = now();

COMMIT;
