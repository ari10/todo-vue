<template>
  <div class="app">
    <div class="card">
      <h1>TODO LIST HARI INI</h1>
      <div v-if="showToast" class="toast">
  {{ toastMessage }}
</div>

<p class="time-now">
  ⏰ Sekarang: {{ new Date(now).toLocaleTimeString() }}
</p>
      <div class="input-group">
        <input v-model="newTodo" placeholder="Tulis todo..." />
        <input type="datetime-local" v-model="newDeadline" />
        <button @click="addTodo">Tambah</button>
        
      </div>


      <ol class="todo-list">
        <TodoItem
          v-for="(todo, index) in todos"
          :key="index"
          :todo="todo"
          :index="index"
          @remove="removeTodo(index)"
          @toggle="toggleTodo(index)"
        />
      </ol>

      <div class="summary">
        <p>Total todo: <strong>{{ totalTodo }}</strong></p>
        <p>Todo selesai: <strong>{{ totalDone }}</strong></p>
      <p><button @click="fetchTodos" :disabled="loading">
  {{ loading ? 'Loading...' : '🔄 Refresh' }}
</button>
<button @click="clearTodos" class="danger">
  🗑️ Reset Semua
</button>
</p>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, watch, computed, onMounted, onUnmounted } from 'vue'
import TodoItem from './components/TodoItem.vue'

/* =====================
   STATE
===================== */
const newTodo = ref('')
const newDeadline = ref('')
const todos = ref([])
const loading = ref(false)
const error = ref(null)
const hasAlerted = ref(false)
const showToast = ref(false)
const toastMessage = ref('')
const STORAGE_KEY = 'vue-todo-list'

/* =====================
   TIME (REAKTIF)
===================== */
const now = ref(Date.now())

const timer = setInterval(() => {
  now.value = Date.now()
}, 1000)

onUnmounted(() => {
  clearInterval(timer)
})

/* =====================
   COMPUTED
===================== */
const totalTodo = computed(() => todos.value.length)

const totalDone = computed(() =>
  todos.value.filter(todo => todo.done).length
)

const overdueTodos = computed(() =>
  todos.value.filter(todo =>
    todo.deadline &&
    !todo.done &&
    new Date(todo.deadline).getTime() < now.value
  )
)
function clearTodos() {
  if (!confirm('Yakin hapus semua todo?')) return
  todos.value = []
  localStorage.removeItem(STORAGE_KEY)
}

/* =====================
   METHODS
===================== */
function addTodo() {
  if (newTodo.value.trim() === '' || !newDeadline.value) return

todos.value.push({
  text: newTodo.value,
  done: false,
  deadline: newDeadline.value,
  createdAt: Date.now()
})


  newTodo.value = ''
  newDeadline.value = ''
}

function toggleTodo(index) {
  todos.value[index].done = !todos.value[index].done
}

function removeTodo(index) {
  todos.value.splice(index, 1)
}
function loadTodos() {
  const saved = localStorage.getItem(STORAGE_KEY)
  if (saved) {
    try {
      todos.value = JSON.parse(saved)
    } catch (e) {
      console.error('Gagal parse localStorage')
    }
  }
}

/* =====================
   WATCH (ALERT SEKALI)
===================== */
watch(overdueTodos, (value) => {
  if (value.length > 0 && !hasAlerted.value) {
    toastMessage.value = '⚠️ Ada todo yang melewati deadline!'
    showToast.value = true
    hasAlerted.value = true

    setTimeout(() => {
      showToast.value = false
    }, 3000)
  }

  if (value.length === 0) {
    hasAlerted.value = false
  }
})
watch(
  todos,
  (value) => {
    localStorage.setItem(STORAGE_KEY, JSON.stringify(value))
  },
  { deep: true }
)
/* =====================
   API
===================== */
async function fetchTodos() {
  loading.value = true
  error.value = null

  try {
    const res = await fetch(
      'https://jsonplaceholder.typicode.com/todos?_limit=5'
    )
    const data = await res.json()

  todos.value = data.map(todo => ({
  text: todo.title,
  done: todo.completed,
  deadline: null,
  createdAt: Date.now()
}))

  } catch (err) {
    error.value = 'Gagal mengambil data'
  } finally {
    loading.value = false
  }
}

/* =====================
   LIFECYCLE
===================== */
onMounted(() => {
  loadTodos()

  // kalau kosong, baru fetch API
  if (todos.value.length === 0) {
    fetchTodos()
  }
})

</script>

<style scoped>
.app {
  min-height: 100vh;
  display: flex;
  justify-content: center;
  align-items: center;
  background: #1e1e1e;
  padding: 16px;
  color: #f5f5f5;
  font-family: Inter, system-ui, sans-serif;
}

.card {
  width: 100%;
  max-width: 420px;
  background: #2a2a2a;
  padding: 20px;
  border-radius: 14px;
  box-shadow: 0 20px 40px rgba(0, 0, 0, 0.4);
  box-sizing: border-box; /* 🔑 PENTING */
  
}

h1 {
  text-align: center;
  margin-bottom: 16px;
  font-size: 1.4rem;
  letter-spacing: 1px;
}

.input-group {
  display: flex;
  gap: 8px;
  margin-bottom: 16px;
}

.input-group input,
.input-group button {
  box-sizing: border-box;
}

.input-group input {
  flex: 1;
  padding: 10px 12px;
  border-radius: 8px;
  border: none;
  background: #3a3a3a;
  color: #fff;
}

.input-group input::placeholder {
  color: #aaa;
}

.input-group button {
  padding: 10px 14px;
  border-radius: 8px;
  border: none;
  background: #4f46e5;
  color: white;
  font-weight: 600;
  cursor: pointer;
}

.input-group button:hover {
  background: #4338ca;
}

.todo-list {
  padding-left: 16px;
  margin-bottom: 16px;
}

.summary {
  border-top: 1px solid #444;
  padding-top: 12px;
  font-size: 14px;
  opacity: 0.9;
}

/* 📱 MOBILE FIX FINAL */
@media (max-width: 480px) {
  .input-group {
    flex-direction: column;
  }

  .input-group input,
  .input-group button {
    width: 100%;
  }
}
.toast {
  position: fixed;
  bottom: 20px;
  right: 20px;
  background: #dc2626;
  color: white;
  padding: 12px 16px;
  border-radius: 8px;
  font-size: 14px;
  box-shadow: 0 10px 30px rgba(0,0,0,0.4);
  z-index: 999;
}


</style>
