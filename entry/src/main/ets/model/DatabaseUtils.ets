import { relationalStore } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';

// 定义账单数据结构
export interface AccountRecord {
  id?: number;
  amount: number;
  type: number; // 0: 支出, 1: 收入
  category: string;
  note: string;
  createTime: number;
}

export class DatabaseUtils {
  private static instance: DatabaseUtils;
  private rdbStore: relationalStore.RdbStore | null = null;
  private tableName: string = 'ACCOUNT_TABLE';

  // 单例模式
  public static getInstance(): DatabaseUtils {
    if (!DatabaseUtils.instance) {
      DatabaseUtils.instance = new DatabaseUtils();
    }
    return DatabaseUtils.instance;
  }

  // 初始化数据库
  async initDB(context: common.UIAbilityContext) {
    const config: relationalStore.StoreConfig = {
      name: 'SmartAccountant.db',
      securityLevel: relationalStore.SecurityLevel.S1
    };

    // SQL建表语句
    const sql = `CREATE TABLE IF NOT EXISTS ${this.tableName} (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      amount REAL,
      type INTEGER,
      category TEXT,
      note TEXT,
      createTime INTEGER
    )`;

    try {
      this.rdbStore = await relationalStore.getRdbStore(context, config);
      await this.rdbStore.executeSql(sql);
      console.info('Database initialized successfully');
    } catch (err) {
      console.error(`Init DB failed: ${JSON.stringify(err)}`);
    }
  }

  // 插入数据
  async insertRecord(record: AccountRecord): Promise<number> {
    if (!this.rdbStore) return -1;
    const valueBucket: relationalStore.ValuesBucket = {
      amount: record.amount,
      type: record.type,
      category: record.category,
      note: record.note,
      createTime: record.createTime
    };
    return await this.rdbStore.insert(this.tableName, valueBucket);
  }

  // 查询所有数据（按时间倒序）
  async queryAll(): Promise<AccountRecord[]> {
    if (!this.rdbStore) return [];
    let predicates = new relationalStore.RdbPredicates(this.tableName);
    predicates.orderByDesc('createTime');

    let resultSet = await this.rdbStore.query(predicates);
    let result: AccountRecord[] = [];

    while (resultSet.goToNextRow()) {
      result.push({
        id: resultSet.getLong(resultSet.getColumnIndex('id')),
        amount: resultSet.getDouble(resultSet.getColumnIndex('amount')),
        type: resultSet.getLong(resultSet.getColumnIndex('type')),
        category: resultSet.getString(resultSet.getColumnIndex('category')),
        note: resultSet.getString(resultSet.getColumnIndex('note')),
        createTime: resultSet.getLong(resultSet.getColumnIndex('createTime'))
      });
    }
    resultSet.close();
    return result;
  }

  // 统计数据 (用于图表)
  async getStatistics(): Promise<{income: number, expense: number}> {
    let records = await this.queryAll();
    let income = 0;
    let expense = 0;
    records.forEach(r => {
      if (r.type === 1) income += r.amount;
      else expense += r.amount;
    });
    return { income, expense };
  }
}