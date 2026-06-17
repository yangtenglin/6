#!/bin/bash

NAME="hotel-sim"
DJANGODIR=/var/www/hotel-sim/backend
SOCKFILE=/var/www/hotel-sim/run/gunicorn.sock
USER=www-data
GROUP=www-data
NUM_WORKERS=3
DJANGO_SETTINGS_MODULE=hotel_sim.settings_prod
DJANGO_WSGI_MODULE=hotel_sim.wsgi

echo "Starting $NAME as `whoami`"

cd $DJANGODIR
source venv/bin/activate
export DJANGO_SETTINGS_MODULE=$DJANGO_SETTINGS_MODULE
export PYTHONPATH=$DJANGODIR:$PYTHONPATH

RUNDIR=$(dirname $SOCKFILE)
test -d $RUNDIR || mkdir -p $RUNDIR

exec venv/bin/gunicorn ${DJANGO_WSGI_MODULE}:application \
  --name $NAME \
  --workers $NUM_WORKERS \
  --user=$USER --group=$GROUP \
  --bind=127.0.0.1:8000 \
  --log-level=info \
  --log-file=- \
  --timeout 120
