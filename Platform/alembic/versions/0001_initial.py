"""initial schema: activation_codes + activations

Revision ID: 0001_initial
Revises:
Create Date: 2026-06-11
"""
from __future__ import annotations

from typing import Sequence, Union

import sqlalchemy as sa
from alembic import op


revision: str = "0001_initial"
down_revision: Union[str, None] = None
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    op.create_table(
        "activation_codes",
        sa.Column("code_hash", sa.String(length=64), primary_key=True),
        sa.Column("tier", sa.String(length=16), nullable=False),
        sa.Column("card_expires_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column("batch", sa.String(length=64), nullable=True),
        sa.Column("note", sa.String(length=256), nullable=True),
        sa.Column("issued_at", sa.DateTime(timezone=True), nullable=False, server_default=sa.text("now()")),
        sa.Column("consumed_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column("consumed_by_device", sa.String(length=128), nullable=True),
        sa.Column("revoked_at", sa.DateTime(timezone=True), nullable=True),
    )
    op.create_index("ix_activation_codes_tier", "activation_codes", ["tier"])
    op.create_index("ix_activation_codes_batch", "activation_codes", ["batch"])
    op.create_index("ix_activation_codes_consumed_by_device", "activation_codes", ["consumed_by_device"])
    op.create_index("ix_code_tier_active", "activation_codes", ["tier", "consumed_at", "revoked_at"])

    op.create_table(
        "activations",
        sa.Column("id", sa.Integer, primary_key=True, autoincrement=True),
        sa.Column("device_id", sa.String(length=128), nullable=False),
        sa.Column("code_hash", sa.String(length=64), nullable=True),
        sa.Column("tier", sa.String(length=16), nullable=False),
        sa.Column("started_at", sa.DateTime(timezone=True), nullable=False, server_default=sa.text("now()")),
        sa.Column("expires_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column("last_heartbeat_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column("revoked_at", sa.DateTime(timezone=True), nullable=True),
        sa.ForeignKeyConstraint(
            ["code_hash"],
            ["activation_codes.code_hash"],
            name="fk_activations_code_hash",
            ondelete="SET NULL",
        ),
    )
    op.create_index("ix_activations_device_id", "activations", ["device_id"])
    op.create_index("ix_act_device_active", "activations", ["device_id", "revoked_at", "expires_at"])


def downgrade() -> None:
    op.drop_index("ix_act_device_active", table_name="activations")
    op.drop_index("ix_activations_device_id", table_name="activations")
    op.drop_table("activations")

    op.drop_index("ix_code_tier_active", table_name="activation_codes")
    op.drop_index("ix_activation_codes_consumed_by_device", table_name="activation_codes")
    op.drop_index("ix_activation_codes_batch", table_name="activation_codes")
    op.drop_index("ix_activation_codes_tier", table_name="activation_codes")
    op.drop_table("activation_codes")
