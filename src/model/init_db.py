import sqlite3
import os

def init_db():
    script_dir = os.path.dirname(os.path.abspath(__file__))
    conn = sqlite3.connect(os.path.join(script_dir, 'database.db'))
    c = conn.cursor()
    with open(os.path.join(script_dir, 'schema.sql'), 'r') as f:
        c.executescript(f.read()) 
        conn.commit() 
    with open(os.path.join(script_dir, 'data.sql'), 'r') as f:
        c.executescript(f.read()) 
        conn.commit() 
    conn.close()
    
def get_db_connection():
    script_dir = os.path.dirname(os.path.abspath(__file__)) 
    conn = sqlite3.connect(os.path.join(script_dir, 'database.db'))
    conn.row_factory = sqlite3.Row
    return conn

def test_db_connection(): 
    conn = get_db_connection()
    c = conn.cursor() 
    c.execute('SELECT name FROM skills') 
    skills = c.fetchall() 
    for skill in skills:
        print(dict(skill))
    conn.close()

if __name__ == '__main__':
    test_db_connection()
    