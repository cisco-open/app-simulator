#!/bin/bash
php /tmp/setup.php || exit 1
mysql -uroot -p"${MYSQL_ROOT_PASSWORD}" </tmp/create.sql
