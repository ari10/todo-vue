<template>
  <h1>Todo List Vue</h1>

  <input
    v-model="newTodo"
    placeholder="Tulis todo..."
  />

  <button @click="addTodo">Tambah</button>

  <ol>
    <li v-for="(todo, index) in todos" :key="index">
      {{ todo }}
      <button @click="removeTodo(index)">❌</button>
    </li>
  </ol>

  <p v-if="todos.length === 0">
    Todo masih kosong
  </p>
 <p>Total todo: {{ todos.length }}</p>
</template>

<script setup>
import { ref } from 'vue'

const newTodo = ref('')
const todos = ref([])

function addTodo() {
  if (newTodo.value.trim() === '') return
  todos.value.push(newTodo.value)
  newTodo.value = ''
}

function removeTodo(index) {
  todos.value.splice(index, 1)
}
</script>
