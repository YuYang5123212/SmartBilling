import { relationalStore } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';

// 定义账单数据结构
export interface AccountRecord {
  id?: number;
  amount: number;
  type: number; // 0: 支出, 1: 收入
  category: string;
  note: string;
  createTime: number;
}

// 【修复点1】定义统计结果接口，ArkTS禁止在返回值中使用匿名对象类型
export interface StatsResult {
  income: number;
  expense: number;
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
    // 【修复点2】添加 try-catch 处理异常
    try {
      return await this.rdbStore.insert(this.tableName, valueBucket);
    } catch (err) {
      console.error(`Insert failed: ${JSON.stringify(err)}`);
      return -1;
    }
  }

  // 查询所有数据
  async queryAll(): Promise<AccountRecord[]> {
    if (!this.rdbStore) return [];
    let predicates = new relationalStore.RdbPredicates(this.tableName);
    predicates.orderByDesc('createTime');

    try {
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
    } catch (err) {
      console.error(`Query failed: ${JSON.stringify(err)}`);
      return [];
    }
  }

  // 统计数据
  // 【修复点3】返回类型改为显式的接口 StatsResult
  async getStatistics(): Promise<StatsResult> {
    try {
      let records = await this.queryAll();
      let income = 0;
      let expense = 0;
      records.forEach(r => {
        if (r.type === 1) income += r.amount;
        else expense += r.amount;
      });
      // 【修复点4】返回符合接口的对象
      let res: StatsResult = { income: income, expense: expense };
      return res;
    } catch (e) {
      return { income: 0, expense: 0 };
    }
  }
}