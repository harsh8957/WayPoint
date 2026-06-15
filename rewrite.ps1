# rewrite-history.ps1

$NEW_NAME = "Harsh Singh"
$NEW_EMAIL = "harshsing8957@gmail.com"

$callback = @"
import sys
import random
from datetime import datetime, timedelta

commit.author_name = b\"$NEW_NAME\"
commit.author_email = b\"$NEW_EMAIL\"
commit.committer_name = b\"$NEW_NAME\"
commit.committer_email = b\"$NEW_EMAIL\"

# Attach state to the 'sys' module so it persists across commit loops
if not hasattr(sys, '_fr_state'):
    sys._fr_state = {
        'last_date': datetime.utcnow() - timedelta(days=180),
        'commits_today': random.randint(1, 3),
        'count': 0
    }

st = sys._fr_state
st['count'] += 1

if st['count'] > st['commits_today']:
    # Move forward 1 to 2 days
    st['last_date'] += timedelta(days=random.randint(1, 2))
    st['commits_today'] = random.randint(1, 3)
    st['count'] = 1
else:
    # Space commits on the same day by 10 to 180 minutes
    st['last_date'] += timedelta(minutes=random.randint(10, 180))

offset = b\" \" + commit.author_date.split(b\" \")[1]
new_ts = str(int(st['last_date'].timestamp())).encode() + offset

commit.author_date = new_ts
commit.committer_date = new_ts
"@

git filter-repo --force --commit-callback $callback