
"""Create the initial donors table."""

from alembic import op
import sqlalchemy as sa


# Revision identifiers
revision = "001_donors"
down_revision = None
branch_labels = None
depends_on = None


def upgrade():
    op.create_table(
        "donors",
        sa.Column("donor_id", sa.Integer(), autoincrement=True, nullable=False),
        sa.Column("name", sa.String(length=100), nullable=False),
        sa.Column("age", sa.Integer(), nullable=False),
        sa.Column("gender", sa.String(length=30), nullable=False),
        sa.Column("blood_group", sa.String(length=3), nullable=False),
        sa.Column("phone", sa.String(length=15), nullable=False),
        sa.Column("email", sa.String(length=120), nullable=False),
        sa.Column("city", sa.String(length=100), nullable=False),
        sa.Column("address", sa.Text(), nullable=False),
        sa.Column(
            "availability",
            sa.Boolean(),
            nullable=False,
            server_default=sa.true()
        ),
        sa.Column(
            "created_at",
            sa.TIMESTAMP(),
            nullable=True,
            server_default=sa.text("CURRENT_TIMESTAMP")
        ),
        sa.PrimaryKeyConstraint("donor_id")
    )


def downgrade():
    op.drop_table("donors")
