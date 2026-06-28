const oracledb = require("oracledb");

const dbConfig = {
  user: "system",
  password: "Niha@2412093",
  connectString: "localhost/XE"
};

async function executeQuery(sql, binds = []) {
  let connection;
  try {
    connection = await oracledb.getConnection(dbConfig);
    const result = await connection.execute(sql, binds, {
      outFormat: oracledb.OUT_FORMAT_OBJECT,
      autoCommit: true
    });
    return result.rows;
  } catch (err) {
    console.error("❌ Database Execution Error: ", err.message);
    throw err;
  } finally {
    if (connection) {
      try {
        await connection.close();
      } catch (err) {
        console.error("Error closing connection:", err.message);
      }
    }
  }
}

module.exports = { executeQuery };