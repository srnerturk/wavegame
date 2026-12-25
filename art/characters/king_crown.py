"""The crown of the last king without the king: it rolls over the marble once, and lies still. As large as on his head."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import *  # noqa: E402,F403
from regalia import CROWN_SIZE, crown, put_on  # noqa: E402

start()
put_on(crown(), (0, 0, 0), size=CROWN_SIZE)
finish("king_crown")
