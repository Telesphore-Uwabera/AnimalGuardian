from django.db import migrations


def noop(apps, schema_editor):
    """No operation - default admin creation removed for security"""
    pass


class Migration(migrations.Migration):

    dependencies = [
        ('accounts', '0001_initial'),
    ]

    operations = [
        # Default admin creation removed - use createsuperuser or create_admin command instead
        migrations.RunPython(noop, noop),
    ]

