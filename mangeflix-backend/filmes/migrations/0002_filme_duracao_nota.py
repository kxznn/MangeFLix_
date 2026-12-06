from django.db import migrations, models


class Migration(migrations.Migration):

    dependencies = [
        ("filmes", "0001_initial"),
    ]

    operations = [
        migrations.AddField(
            model_name="filme",
            name="duracao",
            field=models.CharField(blank=True, default="", help_text="Ex.: 2 horas", max_length=30),
        ),
        migrations.AddField(
            model_name="filme",
            name="nota",
            field=models.FloatField(blank=True, help_text="Nota de avaliação (0 a 5)", null=True),
        ),
    ]
